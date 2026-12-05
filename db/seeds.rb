# Demo-only data: all demo accounts share the same password and must not be used for real users.
# Locally, run: bin/rails db:seed
# Heroku does not run seeds automatically. To intentionally seed the production app, first confirm
# the app name and that demo data is appropriate, then run:
#   heroku run --app YOUR_HEROKU_APP bin/rails db:seed
# A real email is needed to receive the password reset email. The demo accounts are not intended for real use, and the password reset email will not be received if a fake email is used.
seed_users = [
  {
    email: "bossman@raid.com",
    username: "bossman",
    name: "I. M. Boss",
    password: "password123",
    password_confirmation: "password123",
    role: "user"
  },
  {
    email: "leader@raid.com",
    username: "teamleader",
    name: "Mike R. Manager",
    password: "password123",
    password_confirmation: "password123",
    role: "user"
  },
  {
    email: "boot@raid.com",
    username: "bootdev",
    name: "L. O. Dev",
    password: "password123",
    password_confirmation: "password123",
    role: "user"
  }
]

users = seed_users.to_h do |attributes|
  user = User.find_by(email: attributes[:email]) || User.find_by(username: attributes[:username]) || User.new
  user.update!(attributes)
  [ attributes[:username], user ]
end

project_names = [ "R@1D", "Rubikey" ]
projects = project_names.to_h do |name|
  project = Project.find_or_initialize_by(name:)
  project.update!(owner: users.fetch("teamleader"))
  [ name, project ]
end

memberships = {
  "teamleader" => "admin",
  "bossman" => "manager",
  "bootdev" => "developer"
}

projects.each_value do |project|
  memberships.each do |username, role|
    membership = project.memberships.find_or_initialize_by(user: users.fetch(username))
    membership.update!(role:)
  end
end

seed_bugs = [
  {
    title: "Nothing Works",
    description: "Literally nothing works",
    replication: "Open the application and attempt to use the main workflow.",
    priority: "urgent",
    status: "open",
    project: "R@1D",
    submitter: "bootdev"
  },
  {
    title: "No login",
    description: "I can't log in.",
    replication: "Enter valid credentials and submit the login form.",
    priority: "high",
    status: "in_progress",
    project: "R@1D",
    submitter: "bossman"
  },
  {
    title: "Cant submit a bug",
    description: "I need to submit a bug.",
    replication: "Open the bug form, fill in all fields, and submit.",
    priority: "medium",
    status: "closed",
    project: "Rubikey",
    submitter: "bootdev"
  },
  {
    title: "Search results are stale",
    description: "Search results do not reflect recent updates.",
    replication: "Update a bug, then search for it by its new title.",
    priority: "low",
    status: "open",
    project: "Rubikey",
    submitter: "bootdev"
  }
]

bugs = seed_bugs.to_h do |attributes|
  bug = Bug.find_or_initialize_by(title: attributes[:title])
  bug.update!(
    title: attributes[:title],
    description: attributes[:description],
    replication: attributes[:replication],
    priority: attributes[:priority],
    status: attributes[:status],
    project: projects.fetch(attributes[:project]),
    user: users.fetch(attributes[:submitter])
  )
  [ attributes[:title], bug ]
end

seed_comments = [
  {
    comment: "This bug is really annoying",
    bug: "Nothing Works",
    user: "bootdev",
    created_at: Time.utc(2026, 11, 1, 9, 0)
  },
  {
    comment: "I don't know why this is happening",
    bug: "No login",
    user: "bossman",
    created_at: Time.utc(2026, 11, 1, 10, 0)
  },
  {
    comment: "Can someone look into this?",
    bug: "Search results are stale",
    user: "teamleader",
    created_at: Time.utc(2026, 11, 1, 11, 0)
  },
  {
    comment: "Is anyone working on this bug?",
    bug: "No login",
    user: "bootdev",
    created_at: Time.utc(2026, 11, 1, 12, 0)
  },
  {
    comment: "We should close this bug as its a duplicate.",
    bug: "Cant submit a bug",
    user: "bossman",
    created_at: Time.utc(2026, 11, 1, 13, 0)
  },
  {
    comment: "I can reproduce this after the latest update.",
    bug: "Search results are stale",
    user: "bootdev",
    created_at: Time.utc(2026, 11, 1, 14, 0)
  }
]

seed_comments.each do |attributes|
  comment = Comment.find_or_initialize_by(comment: attributes[:comment])
  comment.update!(
    bug: bugs.fetch(attributes[:bug]),
    user: users.fetch(attributes[:user]),
    created_at: attributes[:created_at]
  )
end
