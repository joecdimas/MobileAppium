/**
 * Tap an element by accessibility id, falling back to iOS predicate / label.
 */
async function tapById(driver, accessibilityId, fallbackLabel) {
  const byId = await driver.$(`~${accessibilityId}`);
  if (await byId.isExisting()) {
    await byId.waitForDisplayed({ timeout: 15000 });
    await byId.click();
    return;
  }

  if (fallbackLabel) {
    const byName = await driver.$(`~${fallbackLabel}`);
    if (await byName.isExisting()) {
      await byName.waitForDisplayed({ timeout: 15000 });
      await byName.click();
      return;
    }

    const predicate = await driver.$(
      `-ios predicate string:name == "${fallbackLabel}"`
    );
    await predicate.waitForDisplayed({ timeout: 15000 });
    await predicate.click();
  }
}

/**
 * Taps a button inside an in-app XCUIElementTypeAlert (SwiftUI alerts).
 */
async function tapAlertButton(driver, label) {
  const alert = await driver.$('-ios predicate string:type == "XCUIElementTypeAlert"');
  await alert.waitForDisplayed({ timeout: 20000 });

  const button = await alert.$(
    `-ios predicate string:type == "XCUIElementTypeButton" AND label == "${label}"`
  );
  await button.waitForDisplayed({ timeout: 10000 });
  await button.click();
}

/**
 * Accepts the system notification permission alert if it appears.
 */
async function acceptSystemAlertsIfPresent(driver) {
  const allow = await driver.$(
    '-ios predicate string:type == "XCUIElementTypeAlert" AND label CONTAINS "Would Like to Send You Notifications"'
  );
  if (await allow.isExisting()) {
    const allowBtn = await driver.$(
      '-ios predicate string:label == "Allow" OR label == "Allow Notifications"'
    );
    if (await allowBtn.isExisting()) {
      await allowBtn.click();
    } else {
      try {
        await driver.acceptAlert();
      } catch {
        // ignore
      }
    }
  }
}

module.exports = { tapById, tapAlertButton, acceptSystemAlertsIfPresent };
