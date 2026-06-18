const express = require('express');

const aiController = require('./ai.controller');
const { authMiddleware } = require('../../middleware/auth.middleware');

const router = express.Router();

router.post('/chat', authMiddleware, aiController.chat);

module.exports = router;
