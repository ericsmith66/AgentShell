# User Profile Page

**Status**: ready

### Goal
Create a user profile page that displays the user's name, bio, and allows avatar upload.

### Functional Requirements
- Model: User with attributes: name:string, bio:text, avatar:string (with file upload)
- Validation: name required, bio optional, avatar optional
- Routing: GET /users/:id to show user profile page
- View: displays user's name, bio, and avatar (if uploaded)

### Files
- app/models/user.rb
- db/migrate/*_add_user_fields.rb
- config/routes.rb
- app/controllers/users_controller.rb
- app/views/users/show.html.erb
