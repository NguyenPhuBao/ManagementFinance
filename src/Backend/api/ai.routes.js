const express = require('express');
const router = express.Router();
const { authenticate } = require('../middleware/auth');
const chatbotRoutes = require('../modules/ai/features/chatbot/chatbot.routes');

// Tất cả AI routes yêu cầu đăng nhập (user)
router.use(authenticate);

// Trợ lý AI. Đọc hoá đơn và gợi ý danh mục chạy trên thiết bị, máy chủ không mở tuyến cho hai việc đó.
router.use('/chatbot', chatbotRoutes);

module.exports = router;
