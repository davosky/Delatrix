# Dark theme for the Administrate back office, matching the app's daisyUI "dark" theme.
# Called once at boot: add_stylesheet appends without de-duplicating, so no to_prepare.
Administrate::Engine.add_stylesheet("administrate_dark")
