# APP

init_app:
	cd app
	flutter clean
	flutter pub get

run_app:
	cd app
	flutter run -d chrome
