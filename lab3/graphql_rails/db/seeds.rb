data = [
  {
    name: 'Bahia Blanca Resorts', email: 'book@gmail.com',
    description: 'Bahia Blanca is a holiday superior apartment resort situated on the island of Gran Canaria',
    rooms: [
      ['Superior Room', 'One bedroom and bathroom superior apartment with balcony or yard'],
      ['Deluxe 2 bedrooms', 'Exclusive luxury suite 80 m with two bedrooms and bathrooms']
    ]
  },
  {
    name: 'Holiday Club Katinkulta', email: 'therest@gmail.com',
    description: 'The most versatile holiday resort in the Nordic Countries is located in Vuokatti, Finland',
    rooms: [
      ['Single Superior Room', 'Spacious superior-class room with bathroom and balcony'],
      ['Double Superior Room', 'Every room boasts a balcony with a view of the golf course or the Vuokatti hills'],
      ['Double Suite', 'Separate bedroom, living room and bathroom with a sauna']
    ]
  }
]

ActiveRecord::Base.transaction do
  data.each do |attributes|
    rooms = attributes[:rooms]
    resort = Resort.find_or_create_by!(name: attributes[:name]) do |record|
      record.email = attributes[:email]
      record.description = attributes[:description]
    end
    rooms.each do |room_type, description|
      resort.apartments.find_or_create_by!(room_type: room_type) { |room| room.description = description }
    end
  end
end
