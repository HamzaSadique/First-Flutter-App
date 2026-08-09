import jwt from 'jsonwebtoken';
import User from '../models/user models.js';
import { AppError } from '../utils/apierrors.js';

// Protect routes
export const protect = async (req, res, next) => {
  try {
    let token;

    // Check for token in different places
    if (req.headers.authorization?.startsWith('Bearer')) {
      token = req.headers.authorization.split(' ')[1];
    } else if (req.cookies?.token) {
      token = req.cookies.token;
    }

    if (!token) {
      throw new AppError('Not authorized, no token provided', 401);
    }

    try {
      // Verify token
      const decoded = jwt.verify(token, process.env.JWT_SECRET, {
        issuer: 'todo-app',
        audience: 'todo-app-users'
      });

      // Check if user still exists
      const user = await User.findById(decoded.id).select('-__v');
      
      if (!user) {
        throw new AppError('User belonging to this token no longer exists', 401);
      }

      // Check if user is active
      if (!user.isActive) {
        throw new AppError('User account is deactivated', 401);
      }

      // Grant access
      req.user = user;
      next();
    } catch (error) {
      if (error.name === 'TokenExpiredError') {
        throw new AppError('Token has expired', 401);
      }
      if (error.name === 'JsonWebTokenError') {
        throw new AppError('Invalid token', 401);
      }
      throw error;
    }
  } catch (error) {
    next(error);
  }
};

// Authorize by role (for future use)
export const authorize = (...roles) => {
  return (req, res, next) => {
    if (!roles.includes(req.user.role)) {
      return next(
        new AppError(
          `User role ${req.user.role} is not authorized to access this route`,
          403
        )
      );
    }
    next();
  };
};