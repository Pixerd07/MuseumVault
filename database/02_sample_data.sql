-- ============================================================================
-- MuseumVault: Museum Collection & Artifact Conservation System
-- File: 02_sample_data.sql
-- Team: Rishika, Gurshant, Navpreet, Rohit (2nd Year CSE)
-- Description: Fictional sample records for all tables (exceeds Table 7.1 minimums).
-- ============================================================================

USE museumvault;

-- 1. Museum (3 records; min 2)
INSERT INTO Museum (museum_name, address, city, phone, email) VALUES
('Heritage City Museum', '14 Janpath Road, Central Zone', 'New Delhi', '011-23014510', 'info@heritagecitymuseum.example'),
('Deccan Kala Sangrahalaya', '22 Tank Bund Avenue', 'Hyderabad', '040-27651120', 'contact@deccankala.example'),
('Northern Crafts & Folk Museum', '8 Sector 10 Museum Marg', 'Chandigarh', '0172-2740980', 'desk@northerncrafts.example');

-- 2. ArtifactCategory (8 records; min 6)
-- Note: Category 8 (Musical Instruments) is left with zero artifacts to test outer joins and GROUP BY.
INSERT INTO ArtifactCategory (category_name, description) VALUES
('Sculpture', 'Stone, bronze, and carved wooden figures'),
('Painting', 'Miniature paintings, scroll works, and traditional canvases'),
('Pottery & Terracotta', 'Earthenware vessels, seals, and terracotta figurines'),
('Textiles', 'Woven shawls, brocades, and ceremonial garments'),
('Numismatics & Coins', 'Historical coins, medallions, and seals'),
('Manuscripts', 'Palm-leaf manuscripts, calligraphed folios, and scrolls'),
('Arms & Armour', 'Ceremonial blades, shields, and historic armour'),
('Musical Instruments', 'Traditional string, wind, and percussion instruments');

-- 3. Artist (14 records; min 12)
-- Note: Artists 13 and 14 have no linked artifacts in the initial dataset.
INSERT INTO Artist (artist_name, birth_year, country) VALUES
('Raghavendra Varma', 1865, 'India'),
('Meenakshi Sundaram', 1902, 'India'),
('Harbans Singh Gill', 1924, 'India'),
('Amina Begum', 1888, 'India'),
('Devendra Nath Chatterjee', 1910, 'India'),
('Lakshmi Bai Desai', 1935, 'India'),
('Tariq Mahmood', 1895, 'Iran'),
('Kenji Takahashi', 1878, 'Japan'),
('Elena Petrova', 1918, 'Russia'),
('Marco Bellini', 1850, 'Italy'),
('Savitri Devi Verma', 1942, 'India'),
('Vikramaditya Rao', 1929, 'India'),
('Ananya Sen', 1955, 'India'),
('Farhan Qureshi', 1938, 'India');

-- 4. Gallery (8 records; min 6)
-- Museum 1 has 4 galleries; Museum 2 has 2; Museum 3 has 2.
-- Note: Gallery 8 is kept empty (no home artifacts) to demonstrate LEFT JOIN and test cases.
INSERT INTO Gallery (museum_id, gallery_name, floor_no, capacity) VALUES
(1, 'Indus & Early Terracotta Hall', 0, 120),
(1, 'Bronze & Sculpture Gallery', 1, 95),
(1, 'Royal Textiles & Costume Wing', 1, 80),
(1, 'Numismatics & Seals Vault', 2, 50),
(2, 'Miniature Painting Pavilion', 0, 70),
(2, 'Deccan Stone & Metal Room', 1, 85),
(3, 'Punjab Woodwork & Phulkari Gallery', 0, 75),
(3, 'Temporary Storage Preview Room', 2, 30);

-- 5. Staff (11 records; min 10)
INSERT INTO Staff (museum_id, full_name, role, email, hire_date) VALUES
(1, 'Priya Nair', 'Curator', 'priya.nair@heritagecitymuseum.example', '2019-04-12'),
(1, 'Amitabh Joshi', 'Conservator', 'amitabh.joshi@heritagecitymuseum.example', '2018-08-20'),
(1, 'Simranjeet Kaur', 'Registrar', 'simranjeet.kaur@heritagecitymuseum.example', '2020-02-10'),
(1, 'Karanveer Singh', 'Collection Assistant', 'karanveer.singh@heritagecitymuseum.example', '2022-06-15'),
(2, 'Neha Kulkarni', 'Conservator', 'neha.kulkarni@deccankala.example', '2017-11-05'),
(2, 'Deepak Verma', 'Curator', 'deepak.verma@deccankala.example', '2020-09-01'),
(2, 'Pooja Menon', 'Administrator', 'pooja.menon@deccankala.example', '2016-03-18'),
(3, 'Arvind Bhatia', 'Conservator', 'arvind.bhatia@northerncrafts.example', '2021-01-25'),
(3, 'Shalini Gupta', 'Curator', 'shalini.gupta@northerncrafts.example', '2019-07-09'),
(3, 'Manish Tiwari', 'Registrar', 'manish.tiwari@northerncrafts.example', '2023-03-14'),
(1, 'Ritu Chauhan', 'Conservator', 'ritu.chauhan@heritagecitymuseum.example', '2021-10-11');

-- 6. Exhibition (7 records; min 6)
INSERT INTO Exhibition (museum_id, exhibition_title, start_date, end_date, venue, status) VALUES
(1, 'Threads of Heritage: Indian Textiles', '2025-01-15', '2025-04-30', 'Special Exhibition Hall A', 'Completed'),
(1, 'Masterpieces in Bronze and Stone', '2025-11-01', '2026-03-15', 'Bronze & Sculpture Gallery', 'Active'),
(2, 'Colors of the Deccan Court', '2026-02-10', '2026-06-20', 'Miniature Painting Pavilion', 'Active'),
(3, 'Folk Crafts of Northern Plains', '2026-08-01', '2026-11-15', 'Punjab Woodwork & Phulkari Gallery', 'Planned'),
(1, 'Ancient Coins and Trade Routes', '2024-05-01', '2024-09-10', 'Numismatics & Seals Vault', 'Completed'),
(2, 'Blades and Ceremonial Craft', '2026-09-15', '2026-12-20', 'Deccan Stone & Metal Room', 'Planned'),
(3, 'Winter Monsoon Watercolours', '2025-06-01', '2025-08-30', 'Temporary Storage Preview Room', 'Cancelled');

-- 7. Artifact (32 records; min 30)
-- Includes NULL artist_id (unknown creator) and NULL home_gallery_id (in storage / unassigned).
INSERT INTO Artifact (
    accession_no, title, category_id, artist_id, creation_year,
    material, estimated_value, acquisition_date, current_condition, home_gallery_id
) VALUES
('MV-2020-001', 'Chola Style Dancing Bronze', 1, 2, 1930, 'Bronze', 285000.00, '2020-03-14', 'Good', 2),
('MV-2020-002', 'Terracotta Bull Figurine', 3, NULL, -200, 'Terracotta Clay', 95000.00, '2020-04-22', 'Fair', 1),
('MV-2020-003', 'Royal Silk Brocade Shawl', 4, 4, 1915, 'Silk and Gold Thread', 165000.00, '2020-06-10', 'Poor', 3),
('MV-2020-004', 'Deccan Court Garden Miniature', 2, 1, 1898, 'Natural Pigment on Paper', 210000.00, '2020-07-19', 'Good', 5),
('MV-2020-005', 'Carved Sandstone Lotus Panel', 1, NULL, 1150, 'Sandstone', 340000.00, '2020-09-03', 'Fair', 6),
('MV-2021-006', 'Silver Punch-Marked Coin Set', 5, NULL, -150, 'Silver', 145000.00, '2021-01-12', 'Excellent', 4),
('MV-2021-007', 'Phulkari Ceremonial Bagh', 4, 3, 1952, 'Cotton and Silk Floss', 78000.00, '2021-02-27', 'Good', 7),
('MV-2021-008', 'Calligraphed Persian Ghazal Folio', 6, 7, 1922, 'Ink and Gold Leaf on Paper', 190000.00, '2021-04-08', 'Poor', 5),
('MV-2021-009', 'Inlaid Steel Ceremonial Katar', 7, 12, 1956, 'Damascus Steel and Ivory Substitute', 125000.00, '2021-05-19', 'Good', 6),
('MV-2021-010', 'Painted Terracotta Storage Jar', 3, NULL, 450, 'Painted Earthenware', 64000.00, '2021-07-24', 'Critical', 1),
('MV-2021-011', 'Monsoon Landscape Oil Study', 2, 5, 1941, 'Oil on Canvas', 240000.00, '2021-09-15', 'Excellent', 5),
('MV-2021-012', 'Carved Walnut Jewellery Box', 1, 3, 1958, 'Walnut Wood', 52000.00, '2021-11-02', 'Good', 7),
('MV-2022-013', 'Kyoto Ink Scroll of Pine Trees', 2, 8, 1908, 'Ink on Mulberry Paper', 275000.00, '2022-01-18', 'Fair', NULL),
('MV-2022-014', 'Palm-Leaf Astronomy Treatise', 6, 2, 1934, 'Incised Palm Leaf', 155000.00, '2022-03-05', 'Poor', 5),
('MV-2022-015', 'Copper Temple Lamp Stand', 1, 12, 1960, 'Copper Alloy', 88000.00, '2022-04-21', 'Good', 2),
('MV-2022-016', 'Venetian Glass Medallion', 5, 10, 1882, 'Blown Glass and Brass', 132000.00, '2022-06-14', 'Excellent', 4),
('MV-2022-017', 'Handwoven Kashmiri Kani Shawl', 4, 4, 1919, 'Pashmina Wool', 295000.00, '2022-08-09', 'Fair', 3),
('MV-2022-018', 'Ceremonial Round Hide Shield', 7, NULL, 1780, 'Cured Leather and Brass Bosses', 112000.00, '2022-10-12', 'Poor', 6),
('MV-2022-019', 'Glazed Blue Ceramic Bowl', 3, 7, 1926, 'Glazed Stoneware', 74000.00, '2022-11-29', 'Good', 1),
('MV-2023-020', 'Village Harvest Tempera Panel', 2, 6, 1968, 'Tempera on Board', 118000.00, '2023-01-17', 'Excellent', 7),
('MV-2023-021', 'Gold Dinar Reproduction Set', 5, 10, 1889, 'Gold Alloy', 380000.00, '2023-03-04', 'Excellent', 4),
('MV-2023-022', 'Northern Steppe Samovar', 1, 9, 1949, 'Brass and Wood', 92000.00, '2023-04-28', 'Fair', NULL),
('MV-2023-023', 'Illustrated Panchatantra Leaf', 6, 5, 1939, 'Watercolour and Ink on Paper', 160000.00, '2023-06-16', 'Good', 5),
('MV-2023-024', 'Indus Unicorn Seal Impression', 5, NULL, -1900, 'Steatite Stone', 420000.00, '2023-08-07', 'Good', 4),
('MV-2023-025', 'Embroidered Velvet Saddle Cloth', 4, 11, 1972, 'Velvet and Silver Zari', 105000.00, '2023-09-23', 'Good', 3),
('MV-2023-026', 'Terracotta Mother Goddess Figure', 3, NULL, -300, 'Baked Clay', 135000.00, '2023-11-11', 'Fair', 1),
('MV-2024-027', 'Gilded Bronze Bodhisattva Bust', 1, 8, 1912, 'Gilded Bronze', 310000.00, '2024-01-09', 'Excellent', 2),
('MV-2024-028', 'Rustic Terracotta Toy Cart', 3, 11, 1975, 'Terracotta', 28000.00, '2024-02-18', 'Good', 1),
('MV-2024-029', 'Damascened Matchlock Barrel', 7, 12, 1962, 'Wrought Iron and Silver Wire', 175000.00, '2024-04-02', 'Poor', NULL),
('MV-2024-030', 'Botanical Study on Silk', 2, 1, 1894, 'Watercolour on Silk', 142000.00, '2024-05-20', 'Good', 3),
('MV-2024-031', 'Punjabi Brass Lassi Vessel', 3, 3, 1959, 'Hammered Brass', 36000.00, '2024-07-14', 'Excellent', 7),
('MV-2024-032', 'Unidentified Medieval Scroll Fragment', 6, NULL, 1520, 'Handmade Paper', 89000.00, '2024-09-05', 'Critical', NULL);

-- 8. Acquisition (32 records; min 30, 1-to-1 with Artifact)
INSERT INTO Acquisition (artifact_id, acquisition_type, acquisition_date, source_name, acquisition_cost, document_ref) VALUES
(1,  'Purchase', '2020-03-14', 'South India Heritage Gallery Trust', 250000.00, 'ACQ-2020-01'),
(2,  'Transfer', '2020-04-22', 'Central Archaeological Depot', 0.00, 'ACQ-2020-02'),
(3,  'Donation', '2020-06-10', 'Kapur Family Heritage Trust', 0.00, 'ACQ-2020-03'),
(4,  'Purchase', '2020-07-19', 'Deccan Fine Arts House', 185000.00, 'ACQ-2020-04'),
(5,  'Transfer', '2020-09-03', 'Regional Sculpture Reserve', 15000.00, 'ACQ-2020-05'),
(6,  'Bequest',  '2021-01-12', 'Estate of Late Prof. R.K. Sinha', 0.00, 'ACQ-2021-01'),
(7,  'Donation', '2021-02-27', 'Sardar Harjit Singh Family', 0.00, 'ACQ-2021-02'),
(8,  'Purchase', '2021-04-08', 'Old City Manuscript Traders', 160000.00, 'ACQ-2021-03'),
(9,  'Purchase', '2021-05-19', 'Rajputana Crafts Emporium', 110000.00, 'ACQ-2021-04'),
(10, 'Transfer', '2021-07-24', 'Northern Excavation Archive', 5000.00, 'ACQ-2021-05'),
(11, 'Bequest',  '2021-09-15', 'Chatterjee Memorial Foundation', 0.00, 'ACQ-2021-06'),
(12, 'Donation', '2021-11-02', 'Mrs. Gurmeet Kaur', 0.00, 'ACQ-2021-07'),
(13, 'Purchase', '2022-01-18', 'East Asia Cultural Exchange Auction', 245000.00, 'ACQ-2022-01'),
(14, 'Bequest',  '2022-03-05', 'Dr. V.S. Iyer Collection', 0.00, 'ACQ-2022-02'),
(15, 'Purchase', '2022-04-21', 'Southern Metal Guild', 75000.00, 'ACQ-2022-03'),
(16, 'Donation', '2022-06-14', 'Nanda Numismatic Society', 0.00, 'ACQ-2022-04'),
(17, 'Purchase', '2022-08-09', 'Valley Loom Archive', 260000.00, 'ACQ-2022-05'),
(18, 'Transfer', '2022-10-12', 'Fort Museum Reserve Store', 12000.00, 'ACQ-2022-06'),
(19, 'Purchase', '2022-11-29', 'Ceramic Guild Gallery', 62000.00, 'ACQ-2022-07'),
(20, 'Donation', '2023-01-17', 'Desai Arts Collective', 0.00, 'ACQ-2023-01'),
(21, 'Purchase', '2023-03-04', 'Classical Mint Replicas Ltd.', 340000.00, 'ACQ-2023-02'),
(22, 'Bequest',  '2023-04-28', 'Estate of S.K. Khanna', 0.00, 'ACQ-2023-03'),
(23, 'Purchase', '2023-06-16', 'Bengal Folk Paper House', 138000.00, 'ACQ-2023-04'),
(24, 'Transfer', '2023-08-07', 'National Seal Repository', 25000.00, 'ACQ-2023-05'),
(25, 'Donation', '2023-09-23', 'Mehta Textile Foundation', 0.00, 'ACQ-2023-06'),
(26, 'Transfer', '2023-11-11', 'Western Plains Field Unit', 8000.00, 'ACQ-2023-07'),
(27, 'Purchase', '2024-01-09', 'Kyoto Heritage Traders', 280000.00, 'ACQ-2024-01'),
(28, 'Donation', '2024-02-18', 'Verma Craft Studio', 0.00, 'ACQ-2024-02'),
(29, 'Purchase', '2024-04-02', 'Deccan Armoury Collective', 150000.00, 'ACQ-2024-03'),
(30, 'Bequest',  '2024-05-20', 'Varma Family Trust', 0.00, 'ACQ-2024-04'),
(31, 'Donation', '2024-07-14', 'Punjab Cultural Society', 0.00, 'ACQ-2024-05'),
(32, 'Transfer', '2024-09-05', 'State Manuscript Cell', 4000.00, 'ACQ-2024-06');

-- 9. ConservationRecord (24 records; min 20)
-- Artifacts 25..32 have NO conservation records; several artifacts have multiple treatments.
INSERT INTO ConservationRecord (
    artifact_id, staff_id, treatment_date, condition_before,
    treatment_description, condition_after, cost, next_review_date
) VALUES
(1,  2,  '2021-02-15', 'Fair', 'Gentle non-ionic surface cleaning and wax protective coat', 'Good', 4500.00, '2023-02-15'),
(1,  2,  '2024-06-10', 'Good', 'Routine humidity check and microcrystalline wax buffing', 'Good', 2800.00, '2026-06-10'),
(2,  2,  '2021-05-11', 'Poor', 'Salt efflorescence removal and structural crack consolidation', 'Fair', 8200.00, '2024-05-11'),
(3,  11, '2022-01-20', 'Poor', 'Dry vacuuming through mesh and acid-free tissue lining', 'Poor', 9500.00, '2025-01-20'),
(3,  2,  '2024-09-12', 'Poor', 'Silk thread stabilization along frayed border', 'Fair', 11200.00, '2026-09-12'),
(4,  5,  '2022-04-18', 'Fair', 'Pigment consolidation using archival methylcellulose', 'Good', 7400.00, '2025-04-18'),
(5,  5,  '2021-11-09', 'Poor', 'Poultice desalination of sandstone surface', 'Fair', 14500.00, '2024-11-09'),
(5,  5,  '2025-01-22', 'Fair', 'Mortar gap refilling and dust removal', 'Fair', 6800.00, '2027-01-22'),
(6,  2,  '2022-08-03', 'Good', 'Silver tarnish stabilization and inert capsule mounting', 'Excellent', 3200.00, '2026-08-03'),
(7,  8,  '2023-03-14', 'Fair', 'Cotton backing support stitching and light dust cleaning', 'Good', 5100.00, '2026-03-14'),
(8,  5,  '2023-05-29', 'Poor', 'De-acidification misting and Japanese tissue edge mending', 'Poor', 12400.00, '2025-05-29'),
(9,  5,  '2023-07-17', 'Fair', 'Active rust removal and corrosion inhibitor coating', 'Good', 6300.00, '2026-07-17'),
(10, 2,  '2022-09-25', 'Critical', 'Emergency clay fragment re-joining and internal support cradle', 'Poor', 16500.00, '2024-09-25'),
(10, 11, '2025-03-10', 'Critical', 'Second-stage acrylic resin consolidation on rim fracture', 'Critical', 13800.00, '2026-03-10'),
(11, 5,  '2023-10-08', 'Good', 'Surface grime removal and canvas tension adjustment', 'Excellent', 5900.00, NULL),
(12, 8,  '2024-02-19', 'Fair', 'Walnut hinge tightening and natural beeswax polish', 'Good', 3400.00, '2027-02-19'),
(13, 11, '2023-12-04', 'Poor', 'Scroll backing humidification and crease flattening', 'Fair', 15200.00, '2026-12-04'),
(14, 5,  '2024-04-11', 'Poor', 'Lemongrass oil conditioning on brittle palm-leaf folios', 'Poor', 8700.00, '2026-04-11'),
(15, 2,  '2024-07-22', 'Fair', 'Removal of green copper carbonate crust and sealing', 'Good', 4900.00, '2027-07-22'),
(17, 11, '2024-08-30', 'Fair', 'Pashmina moth-proofing cold treatment and gentle brushing', 'Fair', 7600.00, '2026-08-30'),
(18, 5,  '2024-11-15', 'Poor', 'Leather rehydration balm and brass boss polishing', 'Poor', 9100.00, '2026-11-15'),
(20, 8,  '2025-02-07', 'Good', 'Panel frame reinforcement and UV-filter glazing install', 'Excellent', 4200.00, NULL),
(22, 8,  '2025-04-19', 'Fair', 'Internal descaling and brass lid hinge repair', 'Fair', 5600.00, '2027-04-19'),
(24, 2,  '2025-07-03', 'Good', 'Microscopic surface check and custom archival mount', 'Good', 2500.00, '2028-07-03');

-- 10. ExhibitionArtifact (28 records; min 25)
-- Exhibition 1 (5 artifacts), Exhibition 2 (5 artifacts; shares artifacts 1 and 5 with Ex 1? Wait: Ex 1 shares 3, 17, 1, 25, 7 -> let's share 1 and 15 between Ex 1 and Ex 2 for set operations!)
-- Artifacts 28, 29, 30, 31, 32 never appear in ExhibitionArtifact.
INSERT INTO ExhibitionArtifact (exhibition_id, artifact_id, display_start, display_end, display_note) VALUES
(1, 3,  '2025-01-15', '2025-04-30', 'Main textile showcase case 1'),
(1, 7,  '2025-01-15', '2025-04-30', 'Northern folk embroidery wall'),
(1, 17, '2025-02-01', '2025-04-30', 'Climate-controlled pashmina case'),
(1, 25, '2025-01-15', '2025-04-15', 'Ceremonial equestrian section'),
(1, 1,  '2025-01-15', '2025-03-31', 'Opening foyer sculpture highlight'),
(2, 1,  '2025-11-01', '2026-03-15', 'Central pedestal in bronze hall'),
(2, 5,  '2025-11-01', '2026-03-15', 'Stone relief corner alcove'),
(2, 15, '2025-11-15', '2026-03-15', 'Temple metalware vitrine'),
(2, 27, '2025-11-01', '2026-02-28', 'East Asian bronze comparison section'),
(2, 2,  '2025-12-01', '2026-03-15', 'Early terracotta study stand'),
(3, 4,  '2026-02-10', '2026-06-20', 'Deccan court central frame'),
(3, 8,  '2026-02-10', '2026-05-15', 'Low-lux manuscript display'),
(3, 11, '2026-02-10', '2026-06-20', 'Modern regional gallery wall'),
(3, 14, '2026-03-01', '2026-06-20', 'Astronomical treatise case'),
(3, 23, '2026-02-10', '2026-06-20', 'Illustrated narrative table'),
(4, 7,  '2026-08-01', '2026-11-15', 'Phulkari loom feature'),
(4, 12, '2026-08-01', '2026-11-15', 'Carved wood craft table'),
(4, 20, '2026-08-01', '2026-11-15', 'Harvest theme painting wall'),
(4, 22, '2026-08-15', '2026-11-15', 'Metal domestic vessel display'),
(5, 6,  '2024-05-01', '2024-09-10', 'Early silver coinage tray'),
(5, 16, '2024-05-01', '2024-09-10', 'Maritime trade medallions'),
(5, 21, '2024-05-01', '2024-09-10', 'Gold replica high-security case'),
(5, 24, '2024-06-01', '2024-09-10', 'Harappan trade seals section'),
(5, 19, '2024-05-01', '2024-08-15', 'Trade route ceramics context'),
(6, 9,  '2026-09-15', '2026-12-20', 'Ceremonial dagger stand'),
(6, 18, '2026-09-15', '2026-12-20', 'Leather shield spotlight'),
(3, 13, '2026-03-15', '2026-06-01', 'Visiting ink scroll comparison'),
(2, 26, '2025-11-01', '2026-03-15', 'Ancient baked clay showcase');
