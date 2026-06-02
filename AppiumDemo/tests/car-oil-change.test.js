const path = require('path');
const assert = require('node:assert/strict');
const { remote } = require('webdriverio');
const iosCapabilities = require('../config/ios.capabilities');
const { tapById, tapAlertButton, acceptSystemAlertsIfPresent } = require('./helpers');

describe('Maintenance Tracker – car oil change', function () {
  this.timeout(600000);

  /** @type {import('webdriverio').Browser} */
  let driver;

  before(async function () {
    driver = await remote({
      hostname: process.env.APPIUM_HOST || '127.0.0.1',
      port: Number(process.env.APPIUM_PORT || 4723),
      path: '/',
      logLevel: process.env.WDIO_LOG_LEVEL || 'error',
      capabilities: iosCapabilities,
      connectionRetryTimeout: 600000,
      connectionRetryCount: 2,
      waitforTimeout: 30000,
    });

    await acceptSystemAlertsIfPresent(driver);
  });

  after(async function () {
    if (driver) {
      await driver.deleteSession();
    }
  });

  it('opens Car, logs Oil Change, and schedules a future reminder', async function () {
    // Home → Car category
    await tapById(driver, 'category_car', 'Car');
    await acceptSystemAlertsIfPresent(driver);

    // Car grid → Oil Change
    await tapById(driver, 'maintenance_car_oil', 'Oil Change');

    // Confirm maintenance completed (SwiftUI alert)
    await tapAlertButton(driver, 'Yes, I completed it');
    await acceptSystemAlertsIfPresent(driver);

    // Schedule notification for next oil change (default 3 months)
    const setReminder = await driver.$('~button_set_reminder');
    if (await setReminder.isExisting()) {
      await setReminder.click();
    } else {
      await driver.$('~Set Reminder').click();
    }

    // Verify reminder was saved
    const confirmation = await driver.$('~label_reminder_confirmation');
    await confirmation.waitForDisplayed({ timeout: 15000 });

    const text = await confirmation.getText();
    assert.match(text, /Reminder set/i, `Expected confirmation message, got: ${text}`);

    // Oil Change detail screen should show next service due
    const nextDue = await driver.$('-ios predicate string:label CONTAINS "Next service due"');
    assert.ok(await nextDue.isExisting(), 'Next service due section should be visible');
  });
});
