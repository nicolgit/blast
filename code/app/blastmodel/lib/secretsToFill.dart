/// *** Secrets ***
///
/// at built time rename this class to Secrets (remove ToFill from both filename and classname) and
/// replace the values with your own secret values.
///
///
/// to build this project locally, you need to create a secrets.dart file in the blastmodel/lib folder
/// .gitignore will ignore this file so it won't be pushed to the repository
library;

class SecretsToFill {
  static const String oneDriveApplicationId = 'ONEDRIVE_APPLICATION_ID';
  static const String oneDriveFolderApplicationId = 'ONEDRIVE_FOLDER_APPLICATION_ID';
  static const String dropboxApplicationId = 'DROPBOX_APPLICATION_ID';
  static const String dropboxFolderApplicationId = 'DROPBOX_FOLDER_APPLICATION_ID';

  static const String googleWebClientId = 'GOOGLE_WEB_CLIENT_ID';
  static const String googleDesktopClientId = 'GOOGLE_DESKTOP_CLIENT_ID';
  static const String googlePickerApiKey = 'GOOGLE_PICKER_API_KEY'; // web
  static const String googleProjectNumber = 'GOOGLE_PROJECT_NUMBER'; // Picker web

  static const String buildNumber = 'BUILD_NUMBER';
  // Add more secret variables here
}
