# Hausa Novels Native API

Install this folder as a WordPress plugin before testing live native login and catalogue data.

Endpoints are under `/wp-json/hausanovels-native/v1/` and provide:

- public health and homepage catalogue data;
- PIN/password login using the site's existing role rules;
- hashed, revocable 90-day device sessions;
- secure current-user and logout endpoints;
- wallet and monthly audio subscription summaries.

Administrators continue using their passwords. Readers and publishers use the four-digit PIN enforced by the current Hausa Novels theme.

