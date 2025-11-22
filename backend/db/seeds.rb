# Create Admin User
admin = User.find_or_create_by!(email: 'admin@example.com') do |u|
  u.name = 'Admin User'
  u.password = 'password123'
  u.role = 'admin'
end
puts "Admin user created: #{admin.email}"

# Create Doctor User
doctor = User.find_or_create_by!(email: 'ahmet@example.com') do |u|
  u.name = 'Dr. Ahmet Yilmaz'
  u.password = 'password123'
  u.role = 'doctor'
end

if doctor.persisted?
  Doctor.find_or_create_by!(user: doctor) do |d|
    d.branch = 'Kardiyoloji'
    d.available_times = ['09:00-12:00', '13:00-17:00']
  end
end
puts "Doctor user created: #{doctor.email}"

# Create Patient User
patient = User.find_or_create_by!(email: 'ayse@example.com') do |u|
  u.name = 'Ayse Demir'
  u.password = 'password123'
  u.role = 'patient'
end

if patient.persisted?
  Patient.find_or_create_by!(user: patient) do |p|
    p.birthdate = '1990-01-01'
    p.phone = '5551234567'
  end
end
puts "Patient user created: #{patient.email}"
