import User from '../models/user models.js';
import { AppError } from '../utils/apierrors.js';
import { asyncHandler } from '../utils/asyncHandler.js';
import { ResponseHandler } from '../utils/responseHandler.js';

// @desc    Register user
// @route   POST /api/v1/auth/register
// @access  Public
export const register = asyncHandler(async (req, res) => {
  const { name, email, password } = req.body;

  // Check if user exists
  const existingUser = await User.findOne({ email });
  if (existingUser) {
    throw new AppError('User already exists with this email', 400);
  }

  // Create user
  const user = await User.create({ name, email, password });

  // Generate tokens
  const token = user.getSignedJwtToken();
  const refreshToken = user.getRefreshToken();
  await user.save({ validateBeforeSave: false });

  // Set cookie options
  const cookieOptions = {
    expires: new Date(
      Date.now() + process.env.JWT_COOKIE_EXPIRE * 24 * 60 * 60 * 1000
    ),
    httpOnly: true,
    secure: process.env.NODE_ENV === 'production',
    sameSite: 'strict'
  };

  // Remove password from output
  user.password = undefined;

  ResponseHandler.created(res, {
    user: {
      id: user._id,
      name: user.name,
      email: user.email
    },
    token,
    refreshToken
  }, 'Registration successful');

  // Set cookie
  res.cookie('token', token, cookieOptions);
});

// @desc    Login user
// @route   POST /api/v1/auth/login
// @access  Public
export const login = asyncHandler(async (req, res) => {
  const { email, password } = req.body;

  // Check for user
  const user = await User.findOne({ email }).select('+password');
  
  if (!user) {
    throw new AppError('Invalid credentials', 401);
  }

  // Check if account is active
  if (!user.isActive) {
    throw new AppError('Account is deactivated. Please contact support.', 401);
  }

  // Check password
  const isPasswordMatch = await user.matchPassword(password);
  if (!isPasswordMatch) {
    throw new AppError('Invalid credentials', 401);
  }

  // Generate tokens
  const token = user.getSignedJwtToken();
  const refreshToken = user.getRefreshToken();
  
  // Update last login
  user.lastLogin = new Date();
  await user.save({ validateBeforeSave: false });

  // Cookie options
  const cookieOptions = {
    expires: new Date(
      Date.now() + process.env.JWT_COOKIE_EXPIRE * 24 * 60 * 60 * 1000
    ),
    httpOnly: true,
    secure: process.env.NODE_ENV === 'production',
    sameSite: 'strict'
  };

  // Remove password from output
  user.password = undefined;

  ResponseHandler.success(res, {
    user: {
      id: user._id,
      name: user.name,
      email: user.email,
      lastLogin: user.lastLogin
    },
    token,
    refreshToken
  }, 'Login successful');

  // Set cookie
  res.cookie('token', token, cookieOptions);
});

// @desc    Get current user profile
// @route   GET /api/v1/auth/me
// @access  Private
export const getMe = asyncHandler(async (req, res) => {
  const user = await User.findById(req.user.id);
  
  ResponseHandler.success(res, {
    user
  }, 'Profile fetched successfully');
});

// @desc    Logout user / clear cookie
// @route   POST /api/v1/auth/logout
// @access  Private
export const logout = asyncHandler(async (req, res) => {
  // Clear refresh token
  await User.findByIdAndUpdate(req.user.id, { refreshToken: null });

  res.cookie('token', 'none', {
    expires: new Date(Date.now() + 10 * 1000),
    httpOnly: true
  });

  ResponseHandler.success(res, null, 'Logged out successfully');
});

// @desc    Refresh token
// @route   POST /api/v1/auth/refresh-token
// @access  Public
export const refreshToken = asyncHandler(async (req, res) => {
  const { refreshToken } = req.body;

  if (!refreshToken) {
    throw new AppError('Refresh token is required', 400);
  }

  const user = await User.findOne({ refreshToken });
  
  if (!user) {
    throw new AppError('Invalid refresh token', 401);
  }

  const token = user.getSignedJwtToken();
  
  ResponseHandler.success(res, {
    token
  }, 'Token refreshed successfully');
});