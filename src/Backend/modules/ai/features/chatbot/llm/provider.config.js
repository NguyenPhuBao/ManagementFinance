/**
 * Cấu hình dịch vụ LLM CHỈ cho Chatbot AI (DeepSeek).
 */

const { DEFAULT_BASE_URL } = require('./deepseek.provider');

const DEFAULT_DEEPSEEK_MODEL = 'deepseek-flash';

function getDeepseekConfig(env = process.env) {
  return {
    apiKey: env.DEEPSEEK_API_KEY || null,
    model: env.DEEPSEEK_MODEL || DEFAULT_DEEPSEEK_MODEL,
    baseUrl: env.DEEPSEEK_BASE_URL || DEFAULT_BASE_URL,
  };
}

module.exports = { getDeepseekConfig, DEFAULT_DEEPSEEK_MODEL };
