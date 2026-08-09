import { Router } from 'express';
import {
  register,
  login,
  getMe,
  logout,
  refreshToken
} from '../controllers/auth controller.js';
import { protect } from '../middleware/auth.js';
import {
  registerValidation,
  loginValidation
} from '../middleware/validators.js';
import { rateLimit } from 'express-rate-limit';

const router = Router();

// Rate limiting for auth routes
const authLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 20, // limit each IP to 20 requests per windowMs
  message: 'Too many attempts, please try again after 15 minutes'
});

// Public routes
router.post('/register', authLimiter, registerValidation, register);
router.post('/login', authLimiter, loginValidation, login);
router.post('/refresh-token', refreshToken);

// Protected routes
router.use(protect); // All routes below this middleware are protected
router.get('/me', getMe);
router.post('/logout', logout);

export default router;