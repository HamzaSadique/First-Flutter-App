import { Router } from 'express';
import {
  getTodos,
  getTodoStats,
  getTodo,
  createTodo,
  updateTodo,
  deleteTodo,
  toggleTodo,
  bulkDeleteTodos,
  bulkUpdateTodos
} from '../controllers/todo controller.js';
import { protect } from '../middleware/auth.js';
import {
  todoValidation,
  idValidation,
  paginationValidation
} from '../middleware/validators.js';

const router = Router();

// All routes are protected
router.use(protect);

// Stats route
router.get('/stats', getTodoStats);

// Bulk operations
router.delete('/bulk', bulkDeleteTodos);
router.patch('/bulk', bulkUpdateTodos);

// CRUD routes
router.route('/')
  .get(paginationValidation, getTodos)
  .post(todoValidation, createTodo);

router.route('/:id')
  .get(idValidation, getTodo)
  .put(idValidation, todoValidation, updateTodo)
  .delete(idValidation, deleteTodo);

// Toggle route
router.patch('/:id/toggle', idValidation, toggleTodo);

export default router;