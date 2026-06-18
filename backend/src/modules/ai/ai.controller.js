const aiService = require('./ai.service');

const chat = async (req, res, next) => {
  try {
    const result = await aiService.chat(req.body);
    res.json({ success: true, data: result });
  } catch (error) {
    next(error);
  }
};

module.exports = { chat };
