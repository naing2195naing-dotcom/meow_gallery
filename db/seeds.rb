
puts "seedの実行を開始"

if Rails.env.development? || (Rails.env.production? && ENV["ALLOW_PRODUCTION_SEED"] == "true")
  sample_users = [
    { name: "Luna", email: "luna@example.com", image: "sample-user1.png" },
    { name: "Momo", email: "momo@example.com", image: "sample-user2.png" },
    { name: "Oliver", email: "oliver@example.com", image: "sample-user3.png" }
  ]

  sample_users.each do |data|
    User.find_or_create_by!(email_address: data[:email]) do |user|
      user.name = data[:name]
      user.password = ENV.fetch("SEED_USER_PASSWORD")

      user.profile_image.attach(
        io: File.open(Rails.root.join("db", "fixtures", data[:image])),
        filename: data[:image],
        content_type: "image/png"
      )
    end
  end
end

puts "seedの実行が完了しました"
