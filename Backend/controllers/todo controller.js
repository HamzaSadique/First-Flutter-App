import Todo from '../models/todo model.js';
import { AppError } from '../utils/apierrors.js';
import { asyncHandler } from '../utils/asyncHandler.js';
import { ResponseHandler } from '../utils/responseHandler.js';

// @desc    Get all todos with filtering, sorting, and pagination
// @route   GET /api/v1/todos
// @access  Private
export const getTodos = asyncHandler(async (req, res) => {
  // Build query
  let query = { user: req.user.id };

  // Filter by completion status
  if (req.query.completed) {
    query.completed = req.query.completed === 'true';
  }

  // Filter by priority
  if (req.query.priority) {
    query.priority = req.query.priority;
  }

  // Filter by category
  if (req.query.category) {
    query.category = req.query.category;
  }

  // Search by title
  if (req.query.search) {
    query.title = { $regex: req.query.search, $options: 'i' };
  }

  // Filter by due date range
  if (req.query.dueDateFrom || req.query.dueDateTo) {
    query.dueDate = {};
    if (req.query.dueDateFrom) {
      query.dueDate.$gte = new Date(req.query.dueDateFrom);
    }
    if (req.query.dueDateTo) {
      query.dueDate.$lte = new Date(req.query.dueDateTo);
    }
  }

  // Pagination
  const page = parseInt(req.query.page) || 1;
  const limit = parseInt(req.query.limit) || 10;
  const startIndex = (page - 1) * limit;
  
  // Sorting
  let sort = {};
  if (req.query.sort) {
    const sortBy = req.query.sort.split(',').join(' ');
    sort = sortBy;
  } else {
    sort = '-createdAt'; // Default sort by newest
  }

  // Execute query
  const todos = await Todo.find(query)
    .sort(sort)
    .skip(startIndex)
    .limit(limit)
    .lean();

  // Get total count for pagination
  const total = await Todo.countDocuments(query);

  // Pagination result
  const pagination = {
    page,
    limit,
    totalPages: Math.ceil(total / limit),
    total,
    hasNextPage: startIndex + limit < total,
    hasPrevPage: startIndex > 0
  };

  ResponseHandler.paginated(res, todos, pagination);
});

// @desc    Get todo stats
// @route   GET /api/v1/todos/stats
// @access  Private
export const getTodoStats = asyncHandler(async (req, res) => {
  const stats = await Todo.getStats(req.user.id);
  
  ResponseHandler.success(res, {
    stats
  }, 'Stats fetched successfully');
});

// @desc    Get single todo
// @route   GET /api/v1/todos/:id
// @access  Private
export const getTodo = asyncHandler(async (req, res) => {
  const todo = await Todo.findOne({
    _id: req.params.id,
    user: req.user.id
  });

  if (!todo) {
    throw new AppError('Todo not found', 404);
  }

  ResponseHandler.success(res, {
    todo
  }, 'Todo fetched successfully');
});

// @desc    Create todo
// @route   POST /api/v1/todos
// @access  Private
export const createTodo = asyncHandler(async (req, res) => {
  const todoData = {
    ...req.body,
    user: req.user.id
  };

  const todo = await Todo.create(todoData);
  
  ResponseHandler.created(res, {
    todo
  }, 'Todo created successfully');
});

// @desc    Update todo
// @route   PUT /api/v1/todos/:id
// @access  Private
export const updateTodo = asyncHandler(async (req, res) => {
  let todo = await Todo.findById(req.params.id);

  if (!todo) {
    throw new AppError('Todo not found', 404);
  }

  // Check ownership
  if (todo.user.toString() !== req.user.id) {
    throw new AppError('Not authorized to update this todo', 403);
  }

  const allowedFields = [
    'title', 'description', 'completed', 'priority',
    'category', 'tags', 'dueDate', 'order', 'isArchived'
  ];

  // Filter out fields that are not allowed
  const updates = Object.keys(req.body)
    .filter(key => allowedFields.includes(key))
    .reduce((obj, key) => {
      obj[key] = req.body[key];
      return obj;
    }, {});

  todo = await Todo.findByIdAndUpdate(
    req.params.id,
    updates,
    {
      new: true,
      runValidators: true
    }
  );

  ResponseHandler.success(res, {
    todo
  }, 'Todo updated successfully');
});

// @desc    Delete todo
// @route   DELETE /api/v1/todos/:id
// @access  Private
export const deleteTodo = asyncHandler(async (req, res) => {
  const todo = await Todo.findById(req.params.id);

  if (!todo) {
    throw new AppError('Todo not found', 404);
  }

  // Check ownership
  if (todo.user.toString() !== req.user.id) {
    throw new AppError('Not authorized to delete this todo', 403);
  }

  await todo.deleteOne();

  ResponseHandler.success(res, null, 'Todo deleted successfully');
});

// @desc    Toggle todo completion
// @route   PATCH /api/v1/todos/:id/toggle
// @access  Private
export const toggleTodo = asyncHandler(async (req, res) => {
  const todo = await Todo.findOne({
    _id: req.params.id,
    user: req.user.id
  });

  if (!todo) {
    throw new AppError('Todo not found', 404);
  }

  await todo.toggleComplete();

  ResponseHandler.success(res, {
    todo
  }, `Todo ${todo.completed ? 'completed' : 'uncompleted'} successfully`);
});

// @desc    Bulk delete todos
// @route   DELETE /api/v1/todos/bulk
// @access  Private
export const bulkDeleteTodos = asyncHandler(async (req, res) => {
  const { ids } = req.body;

  if (!ids || !Array.isArray(ids) || ids.length === 0) {
    throw new AppError('Please provide an array of todo IDs', 400);
  }

  const result = await Todo.deleteMany({
    _id: { $in: ids },
    user: req.user.id
  });

  ResponseHandler.success(res, {
    deletedCount: result.deletedCount
  }, `${result.deletedCount} todos deleted successfully`);
});

// @desc    Bulk update todos
// @route   PATCH /api/v1/todos/bulk
// @access  Private
export const bulkUpdateTodos = asyncHandler(async (req, res) => {
  const { ids, updates } = req.body;

  if (!ids || !Array.isArray(ids) || ids.length === 0) {
    throw new AppError('Please provide an array of todo IDs', 400);
  }

  const result = await Todo.updateMany(
    {
      _id: { $in: ids },
      user: req.user.id
    },
    updates,
    {
      new: true,
      runValidators: true
    }
  );

  ResponseHandler.success(res, {
    modifiedCount: result.modifiedCount
  }, `${result.modifiedCount} todos updated successfully`);
});