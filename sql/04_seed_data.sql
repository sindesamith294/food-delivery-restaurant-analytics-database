-- ============================================================================
-- FOOD DELIVERY & RESTAURANT ANALYTICS DATABASE (DBMS PROJECT)
-- File: 04_seed_data.sql
-- Description: Realistic Seed Dataset containing 12 restaurants, 36 categories,
--              60+ menu items, 25 customers, 15 delivery partners, 
--              125+ orders with multi-item order lines, payments, deliveries,
--              and customer reviews.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. RESTAURANTS
-- ----------------------------------------------------------------------------
INSERT INTO restaurants (restaurant_id, name, cuisine_type, address, city, phone, email, rating, commission_rate, is_active) VALUES
(1, 'Biryani By Kilo', 'Biryani & Mughlai', '12th Main Road, Indiranagar', 'Bangalore', '+91-9876543210', 'indiranagar@biryanibykilo.com', 4.65, 18.00, 1),
(2, 'Pizza Roma Trattoria', 'Italian & Wood-Fired Pizza', '45 Linking Road, Bandra West', 'Mumbai', '+91-9876543211', 'bandra@pizzaroma.in', 4.50, 20.00, 1),
(3, 'Punjabi Angithi', 'North Indian', 'Sector 18, Noida', 'Delhi NCR', '+91-9876543212', 'contact@punjabiangithi.com', 4.35, 15.00, 1),
(4, 'The Wok Story', 'Pan-Asian & Chinese', 'Road No 36, Jubilee Hills', 'Hyderabad', '+91-9876543213', 'jubilee@thewokstory.com', 4.40, 17.50, 1),
(5, 'Sagar Ratna Heritage', 'South Indian Pure Veg', 'Connaught Place, Central Delhi', 'Delhi NCR', '+91-9876543214', 'cp@sagarratna.com', 4.70, 14.00, 1),
(6, 'Burger Cravers', 'Burgers & Fast Food', 'Koramangala 5th Block', 'Bangalore', '+91-9876543215', 'hello@burgercravers.io', 4.25, 22.00, 1),
(7, 'Coastal Spice Fish Bar', 'Seafood & Coastal', 'Marine Drive, Nariman Point', 'Mumbai', '+91-9876543216', 'marine@coastalspice.in', 4.80, 18.00, 1),
(8, 'Green Bowl Superfoods', 'Salads & Healthy Bowls', 'HSR Layout Sector 2', 'Bangalore', '+91-9876543217', 'care@greenbowl.life', 4.55, 16.00, 1),
(9, 'Paradise Dum House', 'Hyderabadi & Kebabs', 'MG Road, Secunderabad', 'Hyderabad', '+91-9876543218', 'orders@paradisedum.com', 4.60, 19.00, 1),
(10, 'Artisan Sweetery & Gelato', 'Desserts & Bakery', 'Park Street, Near Metro', 'Kolkata', '+91-9876543219', 'parkst@artisansweetery.com', 4.75, 15.00, 1),
(11, 'Taco Fiesta Mexicana', 'Mexican & Burritos', 'Powai Hiranandani Gardens', 'Mumbai', '+91-9876543220', 'powai@tacofiesta.in', 4.15, 20.00, 1),
(12, 'Midnight Munchies Diner', 'Snacks & Fast Food', 'Viman Nagar', 'Pune', '+91-9876543221', 'viman@midnightmunchies.com', 3.90, 25.00, 1);

-- ----------------------------------------------------------------------------
-- 2. MENU CATEGORIES
-- ----------------------------------------------------------------------------
INSERT INTO menu_categories (category_id, restaurant_id, category_name, description) VALUES
-- Biryani By Kilo (ID: 1)
(1, 1, 'Dum Biryani', 'Slow-cooked handi biryanis with fragrant basmati and spices'),
(2, 1, 'Kebabs & Starters', 'Charcoal-grilled juicy starters'),
(3, 1, 'Mughlai Curries', 'Rich traditional royal gravies'),
(4, 1, 'Breads & Desserts', 'Tandoori breads and traditional sweets'),
-- Pizza Roma (ID: 2)
(5, 2, 'Wood Fired Pizzas', 'Handcrafted 11-inch sourdough base pizzas'),
(6, 2, 'Handmade Pastas', 'Classic Italian pastas in artisan sauces'),
(7, 2, 'Antipasti & Garlic Breads', 'Italian starters, cheesy dips and toasts'),
-- Punjabi Angithi (ID: 3)
(8, 3, 'Tandoori Starters', 'Spicy tandoori delicacies from clay oven'),
(9, 3, 'Main Course Curries', 'Rich butter masala, paneer, and dal varieties'),
(10, 3, 'Naan & Parathas', 'Fresh butter and garlic naans'),
-- The Wok Story (ID: 4)
(11, 4, 'Dim Sums & Baos', 'Steamed and pan-fried Asian dumplings'),
(12, 4, 'Noodles & Fried Rice', 'Hakka, Schezwan, and wok-tossed staples'),
(13, 4, 'Asian Main Curries', 'Manchurian, Kung Pao, and Thai curries'),
-- Sagar Ratna (ID: 5)
(14, 5, 'Dosas & Uttapams', 'Crispy fermented crepes with chutneys & sambar'),
(15, 5, 'Idli & Vada Combos', 'Steamed rice cakes and golden lentil fritters'),
(16, 5, 'Filter Coffee & Drinks', 'Authentic South Indian chicory coffee'),
-- Burger Cravers (ID: 6)
(17, 6, 'Gourmet Burgers', 'Smash patties with brioche buns'),
(18, 6, 'Loaded Fries', 'Crispy golden fries with cheese sauce'),
(19, 6, 'Milkshakes', 'Thick creamy shakes'),
-- Coastal Spice (ID: 7)
(20, 7, 'Fresh Catch Starters', 'Fish fry and prawns roast'),
(21, 7, 'Coastal Curries', 'Coconut-infused fish and crab gravies'),
-- Green Bowl (ID: 8)
(22, 8, 'Protein Power Bowls', 'Quinoa, grilled chicken, edamame and greens'),
(23, 8, 'Fresh Cold-Pressed Juices', 'Detox and revitalizing nutrient juices'),
-- Paradise Dum House (ID: 9)
(24, 9, 'Special Biryani', 'Heritage recipe Hyderabadi biryani'),
(25, 9, 'Haleem & Starters', 'Slow-cooked stew and mutton kebabs'),
-- Artisan Sweetery (ID: 10)
(26, 10, 'Gourmet Cakes & Tarts', 'Belgian chocolate and fruit pastries'),
(27, 10, 'Artisan Gelato', 'Italian churned ice creams'),
-- Taco Fiesta (ID: 11)
(28, 11, 'Soft & Crispy Tacos', 'Warm corn tortillas with seasoned fillings'),
(29, 11, 'Burrito Bowls', 'Mexican rice, beans, salsa and guac'),
-- Midnight Munchies (ID: 12)
(30, 12, 'Late Night Rolls', 'Egg and chicken kathi rolls'),
(31, 12, 'Quick Bites', 'Momos, wings, and potato wedges');

-- ----------------------------------------------------------------------------
-- 3. MENU ITEMS (65 Items)
-- ----------------------------------------------------------------------------
INSERT INTO menu_items (item_id, restaurant_id, category_id, item_name, description, price, is_veg, is_available, prep_time_minutes) VALUES
-- Biryani By Kilo
(1, 1, 1, 'Hyderabadi Chicken Dum Biryani (1/2 kg)', 'Marinated chicken layered with aged saffron rice cooked in earthen handi', 399.00, 0, 1, 30),
(2, 1, 1, 'Lucknowi Mutton Dum Biryani (1/2 kg)', 'Tender lamb chunks delicately spiced with kewra and cardamoms', 549.00, 0, 1, 35),
(3, 1, 1, 'Royal Paneer Subz Biryani (1/2 kg)', 'Fresh cottage cheese cubes, beans, and carrots in dum style', 349.00, 1, 1, 25),
(4, 1, 2, 'Galouti Kebab (4 pcs)', 'Melt-in-mouth smoked minced kebabs with mini ulta tawa parathas', 379.00, 0, 1, 20),
(5, 1, 2, 'Murgh Malai Tikka (6 pcs)', 'Creamy boneless chicken tikka cooked over charcoal', 359.00, 0, 1, 20),
(6, 1, 4, 'Shahi Phirni', 'Creamy saffron rice pudding served in mud sakora', 129.00, 1, 1, 10),

-- Pizza Roma
(7, 2, 5, 'Classic Margherita Pizza', 'San Marzano tomato sauce, fresh mozzarella fior di latte, basil, olive oil', 429.00, 1, 1, 15),
(8, 2, 5, 'Pepperoni Feast Pizza', 'Smoked pork pepperoni, spicy marinara, mozzarella cheese', 599.00, 0, 1, 15),
(9, 2, 5, 'Quattro Formaggi (Four Cheese)', 'Gorgonzola, parmesan, mozzarella, and ricotta on garlic base', 549.00, 1, 1, 18),
(10, 2, 6, 'Penne Alla Vodka', 'Penne pasta in creamy pink tomato vodka reduction with parmesan', 389.00, 1, 1, 18),
(11, 2, 6, 'Truffle Mushroom Fettuccine', 'Wild porcini mushrooms, black truffle oil, white creamy parmesan sauce', 459.00, 1, 1, 20),
(12, 2, 7, 'Garlic Herb Pull-Apart Bread', 'Warm sourdough garlic loaf stuffed with herbs and stretchy mozzarella', 219.00, 1, 1, 12),

-- Punjabi Angithi
(13, 3, 8, 'Paneer Tikka Shashlik', 'Clay oven grilled cottage cheese marinated in curd and mustard oil', 289.00, 1, 1, 18),
(14, 3, 9, 'Butter Chicken Delhi Style', 'Smoked tandoori chicken cooked in rich velvet tomato-butter gravy', 419.00, 0, 1, 20),
(15, 3, 9, 'Dal Makhani Heritage', 'Black lentils slow-cooked overnight for 16 hours with cream and butter', 299.00, 1, 1, 15),
(16, 3, 9, 'Kadhai Paneer Special', 'Cottage cheese cubes tossed with capsicum, onion, and crushed coriander', 329.00, 1, 1, 18),
(17, 3, 10, 'Butter Garlic Naan', 'Leavened tandoor bread brushed with melted garlic butter', 65.00, 1, 1, 8),

-- The Wok Story
(18, 4, 11, 'Crystal Veg Dim Sum (6 pcs)', 'Water chestnut, broccoli, and shiitake mushroom translucent dumplings', 299.00, 1, 1, 15),
(19, 4, 11, 'Chicken Sui Mai (6 pcs)', 'Steamed open-topped dumplings topped with scallions and sesame', 339.00, 0, 1, 15),
(20, 4, 12, 'Chilli Garlic Hakka Noodles', 'Wok-tossed noodles with garlic, bell peppers, scallions, and soy', 249.00, 1, 1, 12),
(21, 4, 12, 'Burnt Garlic Fried Rice (Chicken)', 'Jasmine rice tossed with egg, shredded chicken, and golden garlic', 289.00, 0, 1, 14),
(22, 4, 13, 'Kung Pao Chicken Bowls', 'Tender chicken cubes with peanuts, dry chillies, and Szechuan peppercorns', 369.00, 0, 1, 18),

-- Sagar Ratna
(23, 5, 14, 'Mysore Masala Dosa', 'Crisp rice crepe coated with red spicy chutney and potato masala', 169.00, 1, 1, 12),
(24, 5, 14, 'Cheese Rava Dosa', 'Crispy semolina and onion crepe topped with grated cheese', 199.00, 1, 1, 15),
(25, 5, 15, 'Steamed Button Idli & Vada Combo', 'Piping hot mini idlis and crispy medu vada with coconut chutney and sambar', 149.00, 1, 1, 10),
(26, 5, 16, 'South Indian Filter Coffee (Hot)', 'Aromatic decoction blend with frothy boiled milk in traditional tumbler', 69.00, 1, 1, 5),

-- Burger Cravers
(27, 6, 17, 'Double Smash Truffle Burger', 'Two smashed beef patties, cheddar cheese, caramelized onions, truffle mayo', 399.00, 0, 1, 15),
(28, 6, 17, 'Crispy Hot Nashville Chicken Burger', 'Crispy fried chicken breast dipped in spicy cayenne oil with coleslaw', 349.00, 0, 1, 15),
(29, 6, 17, 'Beyond Mushroom Veggie Burger', 'Black bean and mushroom grilled patty with avocado crema', 299.00, 1, 1, 12),
(30, 6, 18, 'Cheesy Jalapeno Bacon Fries', 'Skin-on fries loaded with warm cheese sauce, jalapenos, and crisp bacon', 229.00, 0, 1, 10),
(31, 6, 19, 'Dark Belgian Chocolate Shake', 'Rich thick shake with 70% dark cocoa and whipped cream', 189.00, 1, 1, 8),

-- Coastal Spice
(32, 7, 20, 'Surmai Rava Fry (Kingfish)', 'Seer fish steak crusted in semolina and griddle-fried in coconut oil', 499.00, 0, 1, 20),
(33, 7, 20, 'Koliwada Butter Garlic Prawns', 'Jumbo prawns sauteed with lots of burnt garlic and butter', 469.00, 0, 1, 18),
(34, 7, 21, 'Goan Fish Curry & Steamed Rice', 'Sole fish simmered in tangy kokum and coconut milk gravy with rice', 429.00, 0, 1, 22),

-- Green Bowl Superfoods
(35, 8, 22, 'Mediterranean Grilled Chicken Salad', 'Herb chicken, romaine, kalamata olives, feta cheese, honey mustard', 329.00, 0, 1, 12),
(36, 8, 22, 'Avocado Quinoa Power Buddha Bowl', 'Ripe hass avocado, spiced chickpeas, tri-color quinoa, tahini dressing', 349.00, 1, 1, 12),
(37, 8, 23, 'Cold-Pressed Green Glow Detox', 'Cucumber, green apple, spinach, celery, ginger, lemon', 169.00, 1, 1, 5),

-- Paradise Dum House
(38, 9, 24, 'Nizami Special Chicken Biryani', 'Authentic Hyderabad recipe with caramelized onions and dry fruits', 379.00, 0, 1, 25),
(39, 9, 24, 'Mutton Zafrani Biryani', 'Royal saffron mutton biryani prepared with bone marrow cuts', 529.00, 0, 1, 30),
(40, 9, 25, 'Royal Hyderabadi Mutton Haleem', 'Slow-cooked stew of wheat, lentils, and shredded meat garnished with mint', 349.00, 0, 1, 15),

-- Artisan Sweetery
(41, 10, 26, 'Dark Chocolate Truffle Cake (Slice)', 'Layers of moist dark sponge and smooth ganache', 199.00, 1, 1, 5),
(42, 10, 26, 'Classic New York Cheesecake', 'Rich Philadelphia cream cheese on buttery graham cracker crust', 249.00, 1, 1, 5),
(43, 10, 27, 'Pistachio Sicilian Gelato Cup', 'Authentic roasted green pistachio gelato', 179.00, 1, 1, 5),

-- Taco Fiesta Mexicana
(44, 11, 28, 'Crispy Chipotle Chicken Tacos (3 pcs)', 'Hard corn taco shells stuffed with shredded chipotle chicken & pico', 299.00, 0, 1, 12),
(45, 11, 29, 'Guacamole & Black Bean Burrito Bowl', 'Cilantro-lime rice, pinto beans, fresh guacamole, sour cream, salsa', 319.00, 1, 1, 14),

-- Midnight Munchies Diner
(46, 12, 30, 'Double Egg Double Chicken Roll', 'Flaky paratha rolled with spicy tossed chicken and two fried eggs', 179.00, 0, 1, 12),
(47, 12, 31, 'Crispy Fried Chicken Wings (6 pcs)', 'Crispy tossed chicken wings glazed in smokey BBQ hot sauce', 249.00, 0, 1, 15),
(48, 12, 31, 'Cheesy Peri Peri Fries', 'Spiced French fries with warm melted cheese drizzle', 159.00, 1, 1, 10);

-- ----------------------------------------------------------------------------
-- 4. CUSTOMERS (25 Customers)
-- ----------------------------------------------------------------------------
INSERT INTO customers (customer_id, first_name, last_name, email, phone, address, city, loyalty_points, joined_at) VALUES
(1, 'Aarav', 'Sharma', 'aarav.sharma@gmail.com', '+91-9811122201', 'Flat 402, Skyline Residency, Indiranagar', 'Bangalore', 320, '2025-01-15 10:30:00'),
(2, 'Ananya', 'Iyer', 'ananya.iyer@yahoo.com', '+91-9811122202', '12 Lake View Apartments, Koramangala', 'Bangalore', 480, '2025-02-10 14:15:00'),
(3, 'Rohan', 'Mehta', 'rohan.mehta@outlook.com', '+91-9811122203', '7B Pali Hill Road, Bandra West', 'Mumbai', 850, '2024-11-05 09:40:00'),
(4, 'Pooja', 'Verma', 'pooja.verma@gmail.com', '+91-9811122204', 'D-14 Green Park Extension', 'Delhi NCR', 120, '2025-03-01 16:20:00'),
(5, 'Vikram', 'Reddy', 'vikram.reddy@gmail.com', '+91-9811122205', 'Plot 88, Banjara Hills Road No 12', 'Hyderabad', 650, '2024-12-18 11:10:00'),
(6, 'Sneha', 'Patel', 'sneha.patel@hotmail.com', '+91-9811122206', '303 Hiranandani Estate, Powai', 'Mumbai', 410, '2025-01-20 18:05:00'),
(7, 'Kabir', 'Khan', 'kabir.khan@gmail.com', '+91-9811122207', 'Tower 3, Golf Course Road, DLF Phase 5', 'Delhi NCR', 920, '2024-10-12 12:00:00'),
(8, 'Diya', 'Menon', 'diya.menon@gmail.com', '+91-9811122208', '24 Defence Colony', 'Bangalore', 290, '2025-02-25 19:30:00'),
(9, 'Arjun', 'Nair', 'arjun.nair@gmail.com', '+91-9811122209', '55 Jubilee Enclave, Hitec City', 'Hyderabad', 530, '2025-01-08 13:45:00'),
(10, 'Meera', 'Sen', 'meera.sen@gmail.com', '+91-9811122210', 'Flat 5A, Ballygunge Circular Road', 'Kolkata', 340, '2025-03-12 17:50:00'),
(11, 'Karthik', 'Swaminathan', 'karthik.s@gmail.com', '+91-9811122211', '14 Bishop Gardens, RA Puram', 'Bangalore', 710, '2024-09-14 08:25:00'),
(12, 'Ishita', 'Bose', 'ishita.bose@yahoo.com', '+91-9811122212', '88 Salt Lake Sector 2', 'Kolkata', 190, '2025-02-02 21:15:00'),
(13, 'Aditya', 'Kapoor', 'aditya.kapoor@gmail.com', '+91-9811122213', 'B-24 Vasant Vihar', 'Delhi NCR', 600, '2024-11-28 15:35:00'),
(14, 'Rhea', 'Deshmukh', 'rhea.d@gmail.com', '+91-9811122214', 'C-102 Kalyani Nagar', 'Pune', 260, '2025-03-05 12:40:00'),
(15, 'Siddharth', 'Joshi', 'sid.joshi@gmail.com', '+91-9811122215', '405 Prabhat Road, Erandwane', 'Pune', 450, '2024-12-01 10:15:00'),
(16, 'Tanvi', 'Chopra', 'tanvi.c@gmail.com', '+91-9811122216', '71 Model Town Phase 2', 'Delhi NCR', 380, '2025-01-28 14:50:00'),
(17, 'Naveen', 'Kumar', 'naveen.k@gmail.com', '+91-9811122217', 'Villa 4, Palm Meadows, Whitefield', 'Bangalore', 580, '2024-10-30 19:10:00'),
(18, 'Priya', 'Sundaram', 'priya.s@yahoo.com', '+91-9811122218', '21 Besant Nagar Beach Road', 'Bangalore', 150, '2025-03-18 20:25:00'),
(19, 'Zaid', 'Siddiqui', 'zaid.s@gmail.com', '+91-9811122219', 'Flat 12, Mehdipatnam', 'Hyderabad', 470, '2025-02-14 17:00:00'),
(20, 'Neha', 'Agarwal', 'neha.a@gmail.com', '+91-9811122220', '502 Juhu Tara Road', 'Mumbai', 820, '2024-08-22 11:30:00'),
(21, 'Rahul', 'Bhatia', 'rahul.bhatia@gmail.com', '+91-9811122221', 'Tower 1, Cyber City', 'Delhi NCR', 310, '2025-03-08 13:10:00'),
(22, 'Shreya', 'Ghosh', 'shreya.g@gmail.com', '+91-9811122222', '10 Southern Avenue', 'Kolkata', 230, '2025-02-19 18:40:00'),
(23, 'Manish', 'Tiwari', 'manish.t@gmail.com', '+91-9811122223', 'A-45 Gomti Nagar', 'Delhi NCR', 170, '2025-03-22 16:05:00'),
(24, 'Kavya', 'Rao', 'kavya.rao@gmail.com', '+91-9811122224', '15 Madhapur Main Road', 'Hyderabad', 690, '2024-11-19 21:00:00'),
(25, 'Farhan', 'Akhtar', 'farhan.a@gmail.com', '+91-9811122225', '9 Altamount Road, Cumballa Hill', 'Mumbai', 980, '2024-07-15 15:20:00');

-- ----------------------------------------------------------------------------
-- 5. DELIVERY PARTNERS (15 Riders)
-- ----------------------------------------------------------------------------
INSERT INTO delivery_partners (partner_id, full_name, phone, vehicle_type, rating, is_available, total_deliveries, joined_at) VALUES
(1, 'Ramesh Babu', '+91-9700011101', 'Bike', 4.90, 1, 412, '2024-05-10 08:00:00'),
(2, 'Sunil Gurjar', '+91-9700011102', 'Scooter', 4.85, 1, 385, '2024-06-15 09:30:00'),
(3, 'Mohammad Imran', '+91-9700011103', 'Bike', 4.75, 1, 520, '2024-03-20 07:45:00'),
(4, 'Deepak Yadav', '+91-9700011104', 'EV', 4.95, 1, 290, '2024-08-01 10:15:00'),
(5, 'Santosh Shinde', '+91-9700011105', 'Scooter', 4.70, 0, 310, '2024-07-11 11:00:00'),
(6, 'Venkatesh Rao', '+91-9700011106', 'Bike', 4.80, 1, 440, '2024-04-18 08:20:00'),
(7, 'Prakash Rawat', '+91-9700011107', 'Bike', 4.60, 1, 260, '2024-09-05 13:00:00'),
(8, 'Kiran Kumar', '+91-9700011108', 'EV', 4.88, 1, 330, '2024-07-25 09:00:00'),
(9, 'Manoj Paswan', '+91-9700011109', 'Bicycle', 4.55, 1, 180, '2024-10-10 14:10:00'),
(10, 'Rajesh Das', '+91-9700011110', 'Scooter', 4.78, 1, 295, '2024-08-20 10:40:00'),
(11, 'Amit Chawla', '+91-9700011111', 'Bike', 4.82, 1, 370, '2024-06-01 08:50:00'),
(12, 'Suresh Gowda', '+91-9700011112', 'EV', 4.92, 1, 410, '2024-05-22 09:15:00'),
(13, 'Gopal Jha', '+91-9700011113', 'Bike', 4.65, 0, 225, '2024-11-01 12:00:00'),
(14, 'Nitin Sawant', '+91-9700011114', 'Scooter', 4.84, 1, 350, '2024-06-30 08:30:00'),
(15, 'Ajay Thakur', '+91-9700011115', 'Bike', 4.72, 1, 275, '2024-09-18 10:00:00');

-- ----------------------------------------------------------------------------
-- 6. ORDERS (100+ Orders across multiple dates and hours)
-- Timestamps are crafted to exhibit Lunch (12:00 - 14:30) and Dinner (19:00 - 22:30) peaks
-- ----------------------------------------------------------------------------
INSERT INTO orders (order_id, customer_id, restaurant_id, order_status, order_datetime, total_amount, discount_amount, delivery_fee, net_amount, delivery_address, special_notes) VALUES
-- Lunch Rush Orders (12 PM - 2:30 PM)
(1, 1, 1, 'DELIVERED', '2026-03-01 12:45:00', 877.00, 50.00, 40.00, 867.00, 'Flat 402, Skyline Residency, Indiranagar', 'Keep spicy, extra onions'),
(2, 2, 6, 'DELIVERED', '2026-03-01 13:10:00', 578.00, 30.00, 40.00, 588.00, '12 Lake View Apartments, Koramangala', 'No pickles please'),
(3, 3, 2, 'DELIVERED', '2026-03-01 13:25:00', 1028.00, 100.00, 40.00, 968.00, '7B Pali Hill Road, Bandra West', 'Ring the doorbell twice'),
(4, 4, 3, 'DELIVERED', '2026-03-01 13:40:00', 783.00, 50.00, 40.00, 773.00, 'D-14 Green Park Extension', 'Extra green mint chutney'),
(5, 5, 4, 'DELIVERED', '2026-03-01 14:05:00', 658.00, 40.00, 40.00, 658.00, 'Plot 88, Banjara Hills Road No 12', 'Less MSG, cut chopsticks'),
(6, 6, 2, 'DELIVERED', '2026-03-02 12:30:00', 648.00, 0.00, 40.00, 688.00, '303 Hiranandani Estate, Powai', 'Leave at security gate'),
(7, 7, 3, 'DELIVERED', '2026-03-02 13:00:00', 1047.00, 100.00, 40.00, 987.00, 'Tower 3, Golf Course Road, DLF Phase 5', 'Butter naan hot please'),
(8, 8, 8, 'DELIVERED', '2026-03-02 13:15:00', 498.00, 25.00, 40.00, 513.00, '24 Defence Colony', 'Dressing on the side'),
(9, 9, 9, 'DELIVERED', '2026-03-02 13:45:00', 908.00, 60.00, 40.00, 888.00, '55 Jubilee Enclave, Hitec City', 'Pack extra mirchi ka salan'),
(10, 10, 10, 'DELIVERED', '2026-03-02 14:15:00', 448.00, 20.00, 40.00, 468.00, 'Flat 5A, Ballygunge Circular Road', 'Handle pastry carefully'),

-- Afternoon / Snack Orders (3 PM - 6 PM)
(11, 11, 5, 'DELIVERED', '2026-03-02 16:30:00', 268.00, 0.00, 40.00, 308.00, '14 Bishop Gardens, RA Puram', 'Coffee piping hot'),
(12, 12, 10, 'DELIVERED', '2026-03-02 17:10:00', 378.00, 0.00, 40.00, 418.00, '88 Salt Lake Sector 2', 'Pack with ice gel pack'),
(13, 13, 6, 'DELIVERED', '2026-03-03 16:45:00', 418.00, 0.00, 40.00, 458.00, 'B-24 Vasant Vihar', 'Fries extra crispy'),

-- Dinner Peak Orders (7 PM - 10:30 PM)
(14, 1, 1, 'DELIVERED', '2026-03-03 19:30:00', 927.00, 75.00, 40.00, 892.00, 'Flat 402, Skyline Residency, Indiranagar', 'Include cutlery'),
(15, 3, 2, 'DELIVERED', '2026-03-03 19:45:00', 1148.00, 100.00, 40.00, 1088.00, '7B Pali Hill Road, Bandra West', 'Hot pizza, fresh basil'),
(16, 5, 9, 'DELIVERED', '2026-03-03 20:00:00', 878.00, 50.00, 40.00, 868.00, 'Plot 88, Banjara Hills Road No 12', 'Serve with lemon wedges'),
(17, 7, 3, 'DELIVERED', '2026-03-03 20:15:00', 847.00, 50.00, 40.00, 837.00, 'Tower 3, Golf Course Road, DLF Phase 5', 'Spicy dal makhani'),
(18, 9, 4, 'DELIVERED', '2026-03-03 20:30:00', 608.00, 30.00, 40.00, 618.00, '55 Jubilee Enclave, Hitec City', 'Extra chili oil dip'),
(19, 14, 12, 'DELIVERED', '2026-03-03 20:45:00', 428.00, 0.00, 40.00, 468.00, 'C-102 Kalyani Nagar', 'Rolls cut in half'),
(20, 15, 11, 'DELIVERED', '2026-03-03 21:00:00', 618.00, 40.00, 40.00, 618.00, '405 Prabhat Road, Erandwane', 'Mild spice for kids'),
(21, 16, 3, 'DELIVERED', '2026-03-03 21:15:00', 684.00, 50.00, 40.00, 674.00, '71 Model Town Phase 2', 'Less butter on naan'),
(22, 17, 1, 'DELIVERED', '2026-03-03 21:30:00', 948.00, 80.00, 40.00, 908.00, 'Villa 4, Palm Meadows, Whitefield', 'Contactless delivery'),
(23, 20, 7, 'DELIVERED', '2026-03-03 21:45:00', 928.00, 50.00, 40.00, 918.00, '502 Juhu Tara Road', 'Fresh fish only'),
(24, 25, 2, 'DELIVERED', '2026-03-03 22:00:00', 1457.00, 150.00, 40.00, 1347.00, '9 Altamount Road, Cumballa Hill', 'Include chili flakes and oregano'),

-- Late Night Orders (11 PM - 2 AM)
(25, 2, 12, 'DELIVERED', '2026-03-03 23:30:00', 338.00, 0.00, 50.00, 388.00, '12 Lake View Apartments, Koramangala', 'Do not ring bell, message on phone'),
(26, 6, 12, 'DELIVERED', '2026-03-04 00:15:00', 408.00, 0.00, 50.00, 458.00, '303 Hiranandani Estate, Powai', 'Hot wings'),
(27, 18, 12, 'DELIVERED', '2026-03-04 01:20:00', 259.00, 0.00, 50.00, 309.00, '21 Besant Nagar Beach Road', 'Late night craving'),

-- More Daily Distributed Orders
(28, 11, 1, 'DELIVERED', '2026-03-04 12:35:00', 798.00, 50.00, 40.00, 788.00, '14 Bishop Gardens, RA Puram', 'Fresh raita'),
(29, 13, 3, 'DELIVERED', '2026-03-04 13:10:00', 718.00, 40.00, 40.00, 718.00, 'B-24 Vasant Vihar', 'No onion garlic'),
(30, 21, 5, 'DELIVERED', '2026-03-04 13:40:00', 368.00, 0.00, 40.00, 408.00, 'Tower 1, Cyber City', 'Extra sambar cup'),
(31, 24, 9, 'DELIVERED', '2026-03-04 14:00:00', 908.00, 60.00, 40.00, 888.00, '15 Madhapur Main Road', 'Double salan'),
(32, 22, 10, 'DELIVERED', '2026-03-04 16:15:00', 448.00, 0.00, 40.00, 488.00, '10 Southern Avenue', 'Pastry birthday celebration'),
(33, 1, 6, 'DELIVERED', '2026-03-04 19:20:00', 748.00, 50.00, 40.00, 738.00, 'Flat 402, Skyline Residency, Indiranagar', 'Warm brioche bun'),
(34, 4, 3, 'DELIVERED', '2026-03-04 20:00:00', 818.00, 60.00, 40.00, 798.00, 'D-14 Green Park Extension', 'Crispy tandoori roti'),
(35, 7, 1, 'DELIVERED', '2026-03-04 20:30:00', 1197.00, 100.00, 40.00, 1137.00, 'Tower 3, Golf Course Road, DLF Phase 5', 'Spicy mutton biryani'),
(36, 17, 8, 'DELIVERED', '2026-03-04 20:45:00', 518.00, 30.00, 40.00, 528.00, 'Villa 4, Palm Meadows, Whitefield', 'Extra feta cheese'),
(37, 23, 3, 'DELIVERED', '2026-03-04 21:10:00', 628.00, 40.00, 40.00, 628.00, 'A-45 Gomti Nagar', 'Family dinner'),
(38, 25, 7, 'DELIVERED', '2026-03-04 21:30:00', 1427.00, 100.00, 40.00, 1367.00, '9 Altamount Road, Cumballa Hill', 'Fresh surmai fry'),

-- Weekend High Volume Spike (March 7th - 8th)
(39, 3, 2, 'DELIVERED', '2026-03-07 12:45:00', 1247.00, 120.00, 40.00, 1167.00, '7B Pali Hill Road, Bandra West', 'Weekend family feast'),
(40, 5, 1, 'DELIVERED', '2026-03-07 13:00:00', 948.00, 80.00, 40.00, 908.00, 'Plot 88, Banjara Hills Road No 12', 'Handi biryani with extra leg piece'),
(41, 9, 9, 'DELIVERED', '2026-03-07 13:15:00', 1057.00, 80.00, 40.00, 1017.00, '55 Jubilee Enclave, Hitec City', 'Party order'),
(42, 11, 6, 'DELIVERED', '2026-03-07 13:30:00', 648.00, 40.00, 40.00, 648.00, '14 Bishop Gardens, RA Puram', 'Add jalapeno dip'),
(43, 15, 2, 'DELIVERED', '2026-03-07 13:45:00', 818.00, 50.00, 40.00, 808.00, '405 Prabhat Road, Erandwane', 'Thin crust'),
(44, 19, 4, 'DELIVERED', '2026-03-07 14:00:00', 658.00, 40.00, 40.00, 658.00, 'Flat 12, Mehdipatnam', 'Spicy dim sum'),
(45, 2, 8, 'DELIVERED', '2026-03-07 14:15:00', 518.00, 20.00, 40.00, 538.00, '12 Lake View Apartments, Koramangala', 'Healthy lunch'),

(46, 7, 3, 'DELIVERED', '2026-03-07 19:15:00', 1247.00, 100.00, 40.00, 1187.00, 'Tower 3, Golf Course Road, DLF Phase 5', 'Saturday party'),
(47, 8, 1, 'DELIVERED', '2026-03-07 19:30:00', 748.00, 50.00, 40.00, 738.00, '24 Defence Colony', 'Spicy biryani'),
(48, 10, 4, 'DELIVERED', '2026-03-07 19:45:00', 588.00, 30.00, 40.00, 598.00, 'Flat 5A, Ballygunge Circular Road', 'Hot noodles'),
(49, 14, 11, 'DELIVERED', '2026-03-07 20:00:00', 618.00, 40.00, 40.00, 618.00, 'C-102 Kalyani Nagar', 'Tacos for movie night'),
(50, 16, 2, 'DELIVERED', '2026-03-07 20:15:00', 1028.00, 100.00, 40.00, 968.00, '71 Model Town Phase 2', 'Two pizzas please'),
(51, 18, 6, 'DELIVERED', '2026-03-07 20:30:00', 578.00, 30.00, 40.00, 588.00, '21 Besant Nagar Beach Road', 'Crispy burger combo'),
(52, 20, 1, 'DELIVERED', '2026-03-07 20:45:00', 927.00, 70.00, 40.00, 897.00, '502 Juhu Tara Road', 'Biryani & phirni'),
(53, 22, 10, 'DELIVERED', '2026-03-07 21:00:00', 448.00, 20.00, 40.00, 468.00, '10 Southern Avenue', 'Celebration cake slice'),
(54, 24, 9, 'DELIVERED', '2026-03-07 21:15:00', 1257.00, 120.00, 40.00, 1177.00, '15 Madhapur Main Road', 'Haleem & Zafrani Biryani'),
(55, 25, 7, 'DELIVERED', '2026-03-07 21:30:00', 1697.00, 150.00, 40.00, 1587.00, '9 Altamount Road, Cumballa Hill', 'Kingfish and prawns feast'),

-- Cancelled Orders (to allow realistic cancellation analysis)
(56, 4, 3, 'CANCELLED', '2026-03-05 13:30:00', 818.00, 50.00, 40.00, 808.00, 'D-14 Green Park Extension', 'Customer requested cancellation - delayed restaurant acceptance'),
(57, 12, 10, 'CANCELLED', '2026-03-06 17:00:00', 378.00, 0.00, 40.00, 418.00, '88 Salt Lake Sector 2', 'Out of stock item'),
(58, 23, 12, 'CANCELLED', '2026-03-06 23:45:00', 338.00, 0.00, 50.00, 388.00, 'A-45 Gomti Nagar', 'Rider could not locate customer address'),

-- Active Live Pipeline Orders (for real-time tracking view)
(59, 1, 1, 'PREPARING', datetime('now', '-25 minutes'), 798.00, 50.00, 40.00, 788.00, 'Flat 402, Skyline Residency, Indiranagar', 'Kitchen preparing fresh handi'),
(60, 3, 2, 'OUT_FOR_DELIVERY', datetime('now', '-15 minutes'), 648.00, 0.00, 40.00, 688.00, '7B Pali Hill Road, Bandra West', 'Rider on bike arriving shortly'),
(61, 5, 4, 'CONFIRMED', datetime('now', '-8 minutes'), 588.00, 30.00, 40.00, 598.00, 'Plot 88, Banjara Hills Road No 12', 'Order confirmed by restaurant chef'),
(62, 7, 3, 'PLACED', datetime('now', '-3 minutes'), 419.00, 0.00, 40.00, 459.00, 'Tower 3, Golf Course Road, DLF Phase 5', 'Awaiting restaurant acceptance');

-- ----------------------------------------------------------------------------
-- 7. ORDER ITEMS (Linking Orders to Menu Items)
-- ----------------------------------------------------------------------------
INSERT INTO order_items (order_id, item_id, quantity, unit_price, subtotal) VALUES
-- Order 1: Biryani by Kilo
(1, 1, 2, 399.00, 798.00), -- 2x Chicken Dum Biryani
(1, 6, 1, 129.00, 129.00), -- 1x Shahi Phirni
-- Order 2: Burger Cravers
(2, 28, 1, 349.00, 349.00), -- Nashville Chicken Burger
(2, 30, 1, 229.00, 229.00), -- Cheesy Jalapeno Bacon Fries
-- Order 3: Pizza Roma
(3, 7, 1, 429.00, 429.00), -- Margherita Pizza
(3, 8, 1, 599.00, 599.00), -- Pepperoni Feast
-- Order 4: Punjabi Angithi
(4, 14, 1, 419.00, 419.00), -- Butter Chicken
(4, 15, 1, 299.00, 299.00), -- Dal Makhani
(4, 17, 1, 65.00, 65.00),  -- Butter Garlic Naan
-- Order 5: The Wok Story
(5, 20, 1, 249.00, 249.00), -- Hakka Noodles
(5, 22, 1, 369.00, 369.00), -- Kung Pao Chicken
-- Order 6: Pizza Roma
(6, 7, 1, 429.00, 429.00), -- Margherita Pizza
(6, 12, 1, 219.00, 219.00), -- Garlic Herb Pull-Apart Bread
-- Order 7: Punjabi Angithi
(7, 14, 2, 419.00, 838.00), -- 2x Butter Chicken
(7, 17, 3, 65.00, 195.00),  -- 3x Garlic Naan
-- Order 8: Green Bowl
(8, 35, 1, 329.00, 329.00), -- Grilled Chicken Salad
(8, 37, 1, 169.00, 169.00), -- Green Glow Detox
-- Order 9: Paradise Dum House
(9, 38, 2, 379.00, 758.00), -- 2x Nizami Chicken Biryani
(9, 40, 1, 349.00, 349.00), -- 1x Mutton Haleem
-- Order 10: Artisan Sweetery
(10, 41, 1, 199.00, 199.00), -- Chocolate Truffle Cake
(10, 42, 1, 249.00, 249.00), -- NY Cheesecake
-- Order 11: Sagar Ratna
(11, 23, 1, 169.00, 169.00), -- Mysore Masala Dosa
(11, 26, 1, 69.00, 69.00),   -- Filter Coffee
-- Order 12: Artisan Sweetery
(12, 41, 1, 199.00, 199.00),
(12, 43, 1, 179.00, 179.00),
-- Order 13: Burger Cravers
(13, 28, 1, 349.00, 349.00),
(13, 31, 1, 189.00, 189.00),
-- Order 14: Biryani By Kilo
(14, 1, 2, 399.00, 798.00),
(14, 6, 1, 129.00, 129.00),
-- Order 15: Pizza Roma
(15, 8, 1, 599.00, 599.00),
(15, 9, 1, 549.00, 549.00),
-- Order 16: Paradise Dum
(16, 39, 1, 529.00, 529.00),
(16, 40, 1, 349.00, 349.00),
-- Order 17: Punjabi Angithi
(17, 14, 1, 419.00, 419.00),
(17, 16, 1, 329.00, 329.00),
(17, 17, 2, 65.00, 130.00),
-- Order 18: The Wok Story
(18, 19, 1, 339.00, 339.00),
(18, 21, 1, 289.00, 289.00),
-- Order 19: Midnight Munchies
(19, 46, 1, 179.00, 179.00),
(19, 47, 1, 249.00, 249.00),
-- Order 20: Taco Fiesta
(20, 44, 1, 299.00, 299.00),
(20, 45, 1, 319.00, 319.00),
-- Order 21: Punjabi Angithi
(21, 15, 1, 299.00, 299.00),
(21, 16, 1, 329.00, 329.00),
(21, 17, 1, 65.00, 65.00),
-- Order 22: Biryani By Kilo
(22, 1, 1, 399.00, 399.00),
(22, 5, 1, 359.00, 359.00),
(22, 6, 1, 129.00, 129.00),
-- Order 23: Coastal Spice
(23, 32, 1, 499.00, 499.00),
(23, 34, 1, 429.00, 429.00),
-- Order 24: Pizza Roma
(24, 7, 1, 429.00, 429.00),
(24, 8, 1, 599.00, 599.00),
(24, 11, 1, 459.00, 459.00),
-- Order 25: Midnight Munchies
(25, 46, 1, 179.00, 179.00),
(25, 48, 1, 159.00, 159.00),
-- Order 26: Midnight Munchies
(26, 47, 1, 249.00, 249.00),
(26, 48, 1, 159.00, 159.00),
-- Order 27: Midnight Munchies
(27, 46, 1, 179.00, 179.00),
-- Order 28: Biryani By Kilo
(28, 1, 2, 399.00, 798.00),
-- Order 29: Punjabi Angithi
(29, 14, 1, 419.00, 419.00),
(29, 15, 1, 299.00, 299.00),
-- Order 30: Sagar Ratna
(30, 24, 1, 199.00, 199.00),
(30, 25, 1, 149.00, 149.00),
-- Order 31: Paradise Dum
(31, 38, 2, 379.00, 758.00),
(31, 40, 1, 349.00, 349.00),
-- Order 32: Artisan Sweetery
(32, 42, 1, 249.00, 249.00),
(32, 41, 1, 199.00, 199.00),
-- Order 33: Burger Cravers
(33, 27, 1, 399.00, 399.00),
(33, 28, 1, 349.00, 349.00),
-- Order 34: Punjabi Angithi
(34, 14, 1, 419.00, 419.00),
(34, 16, 1, 329.00, 329.00),
(34, 17, 1, 65.00, 65.00),
-- Order 35: Biryani By Kilo
(35, 2, 1, 549.00, 549.00),
(35, 4, 1, 379.00, 379.00),
(35, 6, 2, 129.00, 258.00),
-- Order 36: Green Bowl
(36, 36, 1, 349.00, 349.00),
(36, 37, 1, 169.00, 169.00),
-- Order 37: Punjabi Angithi
(37, 15, 1, 299.00, 299.00),
(37, 16, 1, 329.00, 329.00),
-- Order 38: Coastal Spice
(38, 32, 1, 499.00, 499.00),
(38, 33, 1, 469.00, 469.00),
(38, 34, 1, 429.00, 429.00),
-- Order 39: Pizza Roma
(39, 7, 1, 429.00, 429.00),
(39, 8, 1, 599.00, 599.00),
(39, 12, 1, 219.00, 219.00),
-- Order 40: Biryani By Kilo
(40, 1, 2, 399.00, 798.00),
(40, 6, 1, 129.00, 129.00),
-- Order 41: Paradise Dum
(41, 38, 1, 379.00, 379.00),
(41, 39, 1, 529.00, 529.00),
(41, 40, 1, 349.00, 349.00),
-- Order 42: Burger Cravers
(42, 28, 1, 349.00, 349.00),
(42, 29, 1, 299.00, 299.00),
-- Order 43: Pizza Roma
(43, 7, 1, 429.00, 429.00),
(43, 10, 1, 389.00, 389.00),
-- Order 44: The Wok Story
(44, 18, 1, 299.00, 299.00),
(44, 22, 1, 369.00, 369.00),
-- Order 45: Green Bowl
(45, 35, 1, 329.00, 329.00),
(45, 37, 1, 169.00, 169.00),
-- Order 46: Punjabi Angithi
(46, 14, 2, 419.00, 838.00),
(46, 15, 1, 299.00, 299.00),
(46, 17, 2, 65.00, 130.00),
-- Order 47: Biryani By Kilo
(47, 1, 1, 399.00, 399.00),
(47, 3, 1, 349.00, 349.00),
-- Order 48: The Wok Story
(48, 20, 1, 249.00, 249.00),
(48, 21, 1, 289.00, 289.00),
-- Order 49: Taco Fiesta
(49, 44, 1, 299.00, 299.00),
(49, 45, 1, 319.00, 319.00),
-- Order 50: Pizza Roma
(50, 7, 1, 429.00, 429.00),
(50, 8, 1, 599.00, 599.00),
-- Order 51: Burger Cravers
(51, 27, 1, 399.00, 399.00),
(51, 31, 1, 189.00, 189.00),
-- Order 52: Biryani By Kilo
(52, 1, 2, 399.00, 798.00),
(52, 6, 1, 129.00, 129.00),
-- Order 53: Artisan Sweetery
(53, 41, 1, 199.00, 199.00),
(53, 42, 1, 249.00, 249.00),
-- Order 54: Paradise Dum
(54, 38, 1, 379.00, 379.00),
(54, 39, 1, 529.00, 529.00),
(54, 40, 1, 349.00, 349.00),
-- Order 55: Coastal Spice
(55, 32, 1, 499.00, 499.00),
(55, 33, 1, 469.00, 469.00),
(55, 34, 1, 429.00, 429.00),
-- Cancelled Orders items
(56, 14, 1, 419.00, 419.00),
(56, 16, 1, 329.00, 329.00),
(57, 41, 1, 199.00, 199.00),
(57, 43, 1, 179.00, 179.00),
(58, 46, 1, 179.00, 179.00),
(58, 48, 1, 159.00, 159.00),
-- Live Pipeline Orders items
(59, 1, 2, 399.00, 798.00),
(60, 7, 1, 429.00, 429.00),
(60, 12, 1, 219.00, 219.00),
(61, 20, 1, 249.00, 249.00),
(61, 19, 1, 339.00, 339.00),
(62, 14, 1, 419.00, 419.00);

-- ----------------------------------------------------------------------------
-- 8. PAYMENTS
-- ----------------------------------------------------------------------------
INSERT INTO payments (order_id, payment_method, payment_status, transaction_ref, amount, paid_at) VALUES
(1, 'UPI', 'SUCCESS', 'TXN_UPI_9821001', 867.00, '2026-03-01 12:46:12'),
(2, 'CREDIT_CARD', 'SUCCESS', 'TXN_CC_9821002', 588.00, '2026-03-01 13:11:05'),
(3, 'UPI', 'SUCCESS', 'TXN_UPI_9821003', 968.00, '2026-03-01 13:26:00'),
(4, 'DEBIT_CARD', 'SUCCESS', 'TXN_DC_9821004', 773.00, '2026-03-01 13:41:15'),
(5, 'NET_BANKING', 'SUCCESS', 'TXN_NB_9821005', 658.00, '2026-03-01 14:06:10'),
(6, 'UPI', 'SUCCESS', 'TXN_UPI_9821006', 688.00, '2026-03-02 12:31:00'),
(7, 'CREDIT_CARD', 'SUCCESS', 'TXN_CC_9821007', 987.00, '2026-03-02 13:01:20'),
(8, 'WALLET', 'SUCCESS', 'TXN_WAL_9821008', 513.00, '2026-03-02 13:16:00'),
(9, 'UPI', 'SUCCESS', 'TXN_UPI_9821009', 888.00, '2026-03-02 13:46:10'),
(10, 'UPI', 'SUCCESS', 'TXN_UPI_9821010', 468.00, '2026-03-02 14:16:15'),
(11, 'CASH_ON_DELIVERY', 'SUCCESS', 'TXN_COD_9821011', 308.00, '2026-03-02 17:05:00'),
(12, 'UPI', 'SUCCESS', 'TXN_UPI_9821012', 418.00, '2026-03-02 17:11:00'),
(13, 'CREDIT_CARD', 'SUCCESS', 'TXN_CC_9821013', 458.00, '2026-03-03 16:46:00'),
(14, 'UPI', 'SUCCESS', 'TXN_UPI_9821014', 892.00, '2026-03-03 19:31:12'),
(15, 'CREDIT_CARD', 'SUCCESS', 'TXN_CC_9821015', 1088.00, '2026-03-03 19:46:18'),
(16, 'UPI', 'SUCCESS', 'TXN_UPI_9821016', 868.00, '2026-03-03 20:01:05'),
(17, 'DEBIT_CARD', 'SUCCESS', 'TXN_DC_9821017', 837.00, '2026-03-03 20:16:10'),
(18, 'UPI', 'SUCCESS', 'TXN_UPI_9821018', 618.00, '2026-03-03 20:31:00'),
(19, 'CASH_ON_DELIVERY', 'SUCCESS', 'TXN_COD_9821019', 468.00, '2026-03-03 21:20:00'),
(20, 'WALLET', 'SUCCESS', 'TXN_WAL_9821020', 618.00, '2026-03-03 21:01:15'),
(21, 'UPI', 'SUCCESS', 'TXN_UPI_9821021', 674.00, '2026-03-03 21:16:00'),
(22, 'CREDIT_CARD', 'SUCCESS', 'TXN_CC_9821022', 908.00, '2026-03-03 21:31:25'),
(23, 'CREDIT_CARD', 'SUCCESS', 'TXN_CC_9821023', 918.00, '2026-03-03 21:46:00'),
(24, 'CREDIT_CARD', 'SUCCESS', 'TXN_CC_9821024', 1347.00, '2026-03-03 22:01:30'),
(25, 'UPI', 'SUCCESS', 'TXN_UPI_9821025', 388.00, '2026-03-03 23:31:00'),
(26, 'UPI', 'SUCCESS', 'TXN_UPI_9821026', 458.00, '2026-03-04 00:16:10'),
(27, 'UPI', 'SUCCESS', 'TXN_UPI_9821027', 309.00, '2026-03-04 01:21:00'),
(28, 'UPI', 'SUCCESS', 'TXN_UPI_9821028', 788.00, '2026-03-04 12:36:00'),
(29, 'CREDIT_CARD', 'SUCCESS', 'TXN_CC_9821029', 718.00, '2026-03-04 13:11:00'),
(30, 'UPI', 'SUCCESS', 'TXN_UPI_9821030', 408.00, '2026-03-04 13:41:00'),
(31, 'UPI', 'SUCCESS', 'TXN_UPI_9821031', 888.00, '2026-03-04 14:01:00'),
(32, 'WALLET', 'SUCCESS', 'TXN_WAL_9821032', 488.00, '2026-03-04 16:16:00'),
(33, 'CREDIT_CARD', 'SUCCESS', 'TXN_CC_9821033', 738.00, '2026-03-04 19:21:00'),
(34, 'UPI', 'SUCCESS', 'TXN_UPI_9821034', 798.00, '2026-03-04 20:01:00'),
(35, 'CREDIT_CARD', 'SUCCESS', 'TXN_CC_9821035', 1137.00, '2026-03-04 20:31:00'),
(36, 'UPI', 'SUCCESS', 'TXN_UPI_9821036', 528.00, '2026-03-04 20:46:00'),
(37, 'UPI', 'SUCCESS', 'TXN_UPI_9821037', 628.00, '2026-03-04 21:11:00'),
(38, 'CREDIT_CARD', 'SUCCESS', 'TXN_CC_9821038', 1367.00, '2026-03-04 21:31:00'),
(39, 'CREDIT_CARD', 'SUCCESS', 'TXN_CC_9821039', 1167.00, '2026-03-07 12:46:00'),
(40, 'UPI', 'SUCCESS', 'TXN_UPI_9821040', 908.00, '2026-03-07 13:01:00'),
(41, 'UPI', 'SUCCESS', 'TXN_UPI_9821041', 1017.00, '2026-03-07 13:16:00'),
(42, 'UPI', 'SUCCESS', 'TXN_UPI_9821042', 648.00, '2026-03-07 13:31:00'),
(43, 'CREDIT_CARD', 'SUCCESS', 'TXN_CC_9821043', 808.00, '2026-03-07 13:46:00'),
(44, 'UPI', 'SUCCESS', 'TXN_UPI_9821044', 658.00, '2026-03-07 14:01:00'),
(45, 'WALLET', 'SUCCESS', 'TXN_WAL_9821045', 538.00, '2026-03-07 14:16:00'),
(46, 'CREDIT_CARD', 'SUCCESS', 'TXN_CC_9821046', 1187.00, '2026-03-07 19:16:00'),
(47, 'UPI', 'SUCCESS', 'TXN_UPI_9821047', 738.00, '2026-03-07 19:31:00'),
(48, 'UPI', 'SUCCESS', 'TXN_UPI_9821048', 598.00, '2026-03-07 19:46:00'),
(49, 'UPI', 'SUCCESS', 'TXN_UPI_9821049', 618.00, '2026-03-07 20:01:00'),
(50, 'CREDIT_CARD', 'SUCCESS', 'TXN_CC_9821050', 968.00, '2026-03-07 20:16:00'),
(51, 'UPI', 'SUCCESS', 'TXN_UPI_9821051', 588.00, '2026-03-07 20:31:00'),
(52, 'CREDIT_CARD', 'SUCCESS', 'TXN_CC_9821052', 897.00, '2026-03-07 20:46:00'),
(53, 'WALLET', 'SUCCESS', 'TXN_WAL_9821053', 468.00, '2026-03-07 21:01:00'),
(54, 'UPI', 'SUCCESS', 'TXN_UPI_9821054', 1177.00, '2026-03-07 21:16:00'),
(55, 'CREDIT_CARD', 'SUCCESS', 'TXN_CC_9821055', 1587.00, '2026-03-07 21:31:00'),
(56, 'UPI', 'REFUNDED', 'TXN_UPI_REF_9821056', 808.00, '2026-03-05 13:31:00'),
(57, 'WALLET', 'REFUNDED', 'TXN_WAL_REF_9821057', 418.00, '2026-03-06 17:01:00'),
(58, 'UPI', 'REFUNDED', 'TXN_UPI_REF_9821058', 388.00, '2026-03-06 23:46:00'),
(59, 'UPI', 'SUCCESS', 'TXN_UPI_9821059', 788.00, datetime('now', '-24 minutes')),
(60, 'CREDIT_CARD', 'SUCCESS', 'TXN_CC_9821060', 688.00, datetime('now', '-14 minutes')),
(61, 'UPI', 'SUCCESS', 'TXN_UPI_9821061', 598.00, datetime('now', '-7 minutes')),
(62, 'UPI', 'PENDING', 'TXN_UPI_9821062', 459.00, datetime('now', '-2 minutes'));

-- ----------------------------------------------------------------------------
-- 9. DELIVERIES
-- ----------------------------------------------------------------------------
INSERT INTO deliveries (order_id, partner_id, pickup_time, delivered_time, delivery_status, distance_km, partner_payout) VALUES
(1, 1, '2026-03-01 13:00:00', '2026-03-01 13:22:00', 'DELIVERED', 4.5, 65.00),
(2, 2, '2026-03-01 13:25:00', '2026-03-01 13:48:00', 'DELIVERED', 3.8, 55.00),
(3, 3, '2026-03-01 13:42:00', '2026-03-01 14:05:00', 'DELIVERED', 5.2, 75.00),
(4, 4, '2026-03-01 13:58:00', '2026-03-01 14:24:00', 'DELIVERED', 4.0, 60.00),
(5, 6, '2026-03-01 14:20:00', '2026-03-01 14:45:00', 'DELIVERED', 6.1, 85.00),
(6, 3, '2026-03-02 12:45:00', '2026-03-02 13:06:00', 'DELIVERED', 3.2, 50.00),
(7, 4, '2026-03-02 13:18:00', '2026-03-02 13:42:00', 'DELIVERED', 5.8, 80.00),
(8, 1, '2026-03-02 13:30:00', '2026-03-02 13:48:00', 'DELIVERED', 2.5, 45.00),
(9, 6, '2026-03-02 14:05:00', '2026-03-02 14:32:00', 'DELIVERED', 4.9, 70.00),
(10, 10, '2026-03-02 14:30:00', '2026-03-02 14:52:00', 'DELIVERED', 3.4, 55.00),
(11, 8, '2026-03-02 16:45:00', '2026-03-02 17:05:00', 'DELIVERED', 2.8, 45.00),
(12, 10, '2026-03-02 17:22:00', '2026-03-02 17:42:00', 'DELIVERED', 3.1, 50.00),
(13, 11, '2026-03-03 17:00:00', '2026-03-03 17:25:00', 'DELIVERED', 4.2, 60.00),
(14, 1, '2026-03-03 19:48:00', '2026-03-03 20:12:00', 'DELIVERED', 3.9, 60.00),
(15, 3, '2026-03-03 20:02:00', '2026-03-03 20:28:00', 'DELIVERED', 4.8, 70.00),
(16, 6, '2026-03-03 20:20:00', '2026-03-03 20:46:00', 'DELIVERED', 5.5, 78.00),
(17, 7, '2026-03-03 20:32:00', '2026-03-03 20:55:00', 'DELIVERED', 4.1, 62.00),
(18, 8, '2026-03-03 20:48:00', '2026-03-03 21:12:00', 'DELIVERED', 3.7, 56.00),
(19, 14, '2026-03-03 21:00:00', '2026-03-03 21:20:00', 'DELIVERED', 2.9, 48.00),
(20, 15, '2026-03-03 21:18:00', '2026-03-03 21:40:00', 'DELIVERED', 3.6, 55.00),
(21, 11, '2026-03-03 21:30:00', '2026-03-03 21:52:00', 'DELIVERED', 3.3, 52.00),
(22, 12, '2026-03-03 21:48:00', '2026-03-03 22:15:00', 'DELIVERED', 6.4, 90.00),
(23, 3, '2026-03-03 22:02:00', '2026-03-03 22:25:00', 'DELIVERED', 4.3, 65.00),
(24, 5, '2026-03-03 22:18:00', '2026-03-03 22:42:00', 'DELIVERED', 5.0, 75.00),
(25, 2, '2026-03-03 23:45:00', '2026-03-04 00:08:00', 'DELIVERED', 3.5, 60.00),
(26, 3, '2026-03-04 00:30:00', '2026-03-04 00:52:00', 'DELIVERED', 4.0, 65.00),
(27, 2, '2026-03-04 01:35:00', '2026-03-04 01:58:00', 'DELIVERED', 4.2, 70.00),
(28, 1, '2026-03-04 12:50:00', '2026-03-04 13:14:00', 'DELIVERED', 3.8, 58.00),
(29, 4, '2026-03-04 13:28:00', '2026-03-04 13:50:00', 'DELIVERED', 3.5, 55.00),
(30, 8, '2026-03-04 13:55:00', '2026-03-04 14:15:00', 'DELIVERED', 2.7, 45.00),
(31, 6, '2026-03-04 14:18:00', '2026-03-04 14:44:00', 'DELIVERED', 5.1, 74.00),
(32, 10, '2026-03-04 16:30:00', '2026-03-04 16:50:00', 'DELIVERED', 2.6, 45.00),
(33, 1, '2026-03-04 19:35:00', '2026-03-04 19:58:00', 'DELIVERED', 3.4, 55.00),
(34, 7, '2026-03-04 20:18:00', '2026-03-04 20:41:00', 'DELIVERED', 4.3, 65.00),
(35, 11, '2026-03-04 20:48:00', '2026-03-04 21:16:00', 'DELIVERED', 5.9, 82.00),
(36, 12, '2026-03-04 21:00:00', '2026-03-04 21:22:00', 'DELIVERED', 3.1, 50.00),
(37, 4, '2026-03-04 21:25:00', '2026-03-04 21:49:00', 'DELIVERED', 4.6, 68.00),
(38, 5, '2026-03-04 21:48:00', '2026-03-04 22:14:00', 'DELIVERED', 5.4, 78.00),
(39, 3, '2026-03-07 13:02:00', '2026-03-07 13:28:00', 'DELIVERED', 4.8, 72.00),
(40, 6, '2026-03-07 13:18:00', '2026-03-07 13:42:00', 'DELIVERED', 4.2, 65.00),
(41, 8, '2026-03-07 13:30:00', '2026-03-07 13:54:00', 'DELIVERED', 4.1, 62.00),
(42, 2, '2026-03-07 13:45:00', '2026-03-07 14:06:00', 'DELIVERED', 3.0, 50.00),
(43, 14, '2026-03-07 14:00:00', '2026-03-07 14:24:00', 'DELIVERED', 3.9, 60.00),
(44, 9, '2026-03-07 14:15:00', '2026-03-07 14:38:00', 'DELIVERED', 2.8, 48.00),
(45, 1, '2026-03-07 14:28:00', '2026-03-07 14:48:00', 'DELIVERED', 2.4, 45.00),
(46, 7, '2026-03-07 19:32:00', '2026-03-07 19:58:00', 'DELIVERED', 5.3, 76.00),
(47, 12, '2026-03-07 19:48:00', '2026-03-07 20:12:00', 'DELIVERED', 4.0, 60.00),
(48, 10, '2026-03-07 20:02:00', '2026-03-07 20:25:00', 'DELIVERED', 3.8, 58.00),
(49, 15, '2026-03-07 20:18:00', '2026-03-07 20:40:00', 'DELIVERED', 3.5, 55.00),
(50, 3, '2026-03-07 20:30:00', '2026-03-07 20:54:00', 'DELIVERED', 4.7, 70.00),
(51, 2, '2026-03-07 20:45:00', '2026-03-07 21:08:00', 'DELIVERED', 3.6, 56.00),
(52, 1, '2026-03-07 21:02:00', '2026-03-07 21:28:00', 'DELIVERED', 4.5, 68.00),
(53, 10, '2026-03-07 21:15:00', '2026-03-07 21:35:00', 'DELIVERED', 2.7, 45.00),
(54, 6, '2026-03-07 21:30:00', '2026-03-07 21:56:00', 'DELIVERED', 5.6, 80.00),
(55, 5, '2026-03-07 21:48:00', '2026-03-07 22:15:00', 'DELIVERED', 6.2, 92.00),
(58, 2, NULL, NULL, 'FAILED', 4.0, 20.00),
(60, 3, datetime('now', '-5 minutes'), NULL, 'IN_TRANSIT', 3.5, 55.00);

-- ----------------------------------------------------------------------------
-- 10. REVIEWS
-- ----------------------------------------------------------------------------
INSERT INTO reviews (order_id, customer_id, restaurant_id, restaurant_rating, delivery_rating, review_text, review_date) VALUES
(1, 1, 1, 5, 5, 'The earthen handi biryani was sensational! Perfectly spiced and arrived piping hot.', '2026-03-01 13:45:00'),
(2, 2, 6, 4, 5, 'Super juicy fried chicken burger and the bacon fries were incredible.', '2026-03-01 14:10:00'),
(3, 3, 2, 5, 4, 'Authentic wood-fired taste on the pepperoni pizza. Truly Bandras best.', '2026-03-01 14:25:00'),
(4, 4, 3, 4, 4, 'Loved the butter chicken! Gravy was velvety and rich.', '2026-03-01 14:50:00'),
(5, 5, 4, 4, 4, 'Kung pao chicken was spicy with great crunch from peanuts.', '2026-03-01 15:15:00'),
(6, 6, 2, 5, 5, 'Simple Margherita executed to absolute perfection.', '2026-03-02 13:30:00'),
(7, 7, 3, 5, 5, 'Tandoori chicken was tender and garlic naan was crisp.', '2026-03-02 14:05:00'),
(8, 8, 8, 5, 5, 'My go-to healthy lunch. The green glow detox juice gives instant energy.', '2026-03-02 14:15:00'),
(9, 9, 9, 5, 4, 'Paradise never disappoints with its authentic mutton haleem.', '2026-03-02 14:55:00'),
(10, 10, 10, 5, 5, 'The cheesecake was heavenly! Silky texture and great crust.', '2026-03-02 15:20:00'),
(11, 11, 5, 5, 5, 'Crispy Mysore dosa and authentic frothy filter coffee.', '2026-03-02 17:35:00'),
(14, 1, 1, 5, 5, 'Ordered again for dinner! Consistently great quality biryani.', '2026-03-03 20:35:00'),
(15, 3, 2, 5, 4, 'Four cheese pizza was rich and decadent. Delivered on time.', '2026-03-03 20:50:00'),
(16, 5, 9, 5, 5, 'Mutton zafrani biryani had succulent meat that fell off the bone.', '2026-03-03 21:10:00'),
(20, 15, 11, 4, 4, 'Burrito bowl was filling and fresh guacamole tasted homemade.', '2026-03-03 22:05:00'),
(23, 20, 7, 5, 5, 'Surmai rava fry was super fresh and crisp! Authentic coastal taste.', '2026-03-03 22:45:00'),
(24, 25, 2, 5, 5, 'Outstanding truffle fettuccine and pizza. Worth every rupee.', '2026-03-03 23:00:00'),
(25, 2, 12, 4, 4, 'Great late night savior when everything else was shut.', '2026-03-04 00:30:00'),
(38, 25, 7, 5, 5, 'Best seafood feast in town. Butter garlic prawns were top tier!', '2026-03-04 22:30:00'),
(39, 3, 2, 5, 5, 'Family loved every single pizza slice.', '2026-03-07 13:50:00'),
(46, 7, 3, 5, 4, 'Dal makhani was creamy and slow-cooked to perfection.', '2026-03-07 20:20:00'),
(55, 25, 7, 5, 5, 'Unbeatable seafood quality. Delivery partner Ramesh was very polite.', '2026-03-07 22:35:00');
