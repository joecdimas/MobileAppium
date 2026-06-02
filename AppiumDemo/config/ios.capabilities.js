const path = require('path');

const defaultAppPath = path.resolve(
  __dirname,
  '../../iOS App/MaintenanceTracker/DerivedData/Build/Products/Debug-iphonesimulator/MaintenanceTracker.app'
);

module.exports = {
  platformName: 'iOS',
  'appium:automationName': 'XCUITest',
  'appium:deviceName': process.env.IOS_DEVICE_NAME || 'iPhone 17',
  'appium:platformVersion': process.env.IOS_PLATFORM_VERSION || '26.1',
  'appium:app': process.env.APP_PATH || defaultAppPath,
  'appium:bundleId': 'com.example.MaintenanceTracker',
  'appium:noReset': process.env.NO_RESET === 'true',
  'appium:autoAcceptAlerts': true,
  'appium:newCommandTimeout': 300,
  'appium:wdaLaunchTimeout': 600000,
  'appium:wdaConnectionTimeout': 240000,
  'appium:wdaStartupRetries': 4,
  'appium:wdaStartupRetryInterval': 20000,
  'appium:showXcodeLog': process.env.SHOW_XCODE_LOG === 'true',
};
