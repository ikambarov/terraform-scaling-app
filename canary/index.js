const synthetics = require('@aws/synthetics-puppeteer');
const log = require('@aws/synthetics-logger');

exports.handler = async () => {
  const page = await synthetics.getPage();
  const targetUrl = process.env.TARGET_URL;

  if (!targetUrl) {
    throw new Error('TARGET_URL is required');
  }

  await synthetics.executeStep('load-app', async () => {
    const response = await page.goto(targetUrl, {
      waitUntil: 'networkidle0',
      timeout: 30000
    });

    const status = response ? response.status() : 0;
    log.info(`Loaded ${targetUrl} with status ${status}`);

    if (status < 200 || status >= 400) {
      throw new Error(`Unexpected HTTP status ${status}`);
    }
  });
};
