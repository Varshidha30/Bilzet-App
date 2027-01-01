# Bilzet (Module 1: foundation, Module 2: billing)

## Run
    flutter create . --project-name bilzet --platforms android,ios
    flutter pub get
    flutter test
    flutter run

`flutter create .` adds the android/ios folders. If it adds test/widget_test.dart, delete that file.

## Push for Rathika
    git init
    git add .
    git commit -m "App foundation and billing"
    git branch -M foundation
    git remote add origin <your-repo-url>
    git push -u origin foundation
