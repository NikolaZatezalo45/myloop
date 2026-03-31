# Create an admin user
admin = User.find_or_create_by!(cell_number: "0123456789") do |user|
  user.full_name = "Admin User"
  user.password = "1234"
  user.role = :admin # Set role directly as admin (0)
end

# Create a business for admin
business = Business.find_or_create_by!(name: "Test Business") do |b|
  b.created_at = Time.current
end

# Associate admin with the business
admin.update!(business: business)

# Create two employees for the business
2.times do |i|
  business.users.find_or_create_by!(cell_number: "071111111#{i}") do |user|
    user.full_name = "Employee #{i + 1}"
    user.password = "1234"
    user.role = :employee # Set role as employee (1)
  end
end

# Create three clients for the business
3.times do |i|
  business.users.find_or_create_by!(cell_number: "072222222#{i}") do |user|
    user.full_name = "Business Client #{i + 1}"
    user.password = "1234"
    user.role = :client # Set role as client (2)
  end
end

puts "Seeding complete!"
