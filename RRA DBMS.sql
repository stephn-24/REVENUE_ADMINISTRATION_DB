CREATE TABLE taxpayer (
    taxpayer_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, 
    taxpayer_tin VARCHAR(20) NOT NULL UNIQUE, 
    taxpayer_name VARCHAR(150) NOT NULL, 
    taxpayer_type VARCHAR(100) NOT NULL, 
    registration_date DATE NOT NULL DEFAULT CURRENT_DATE, 
    CONSTRAINT chk_taxpayer_type CHECK (taxpayer_type IN ('Individual', 'Company'))
);

CREATE TABLE tax_center (
    tax_center_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    center_name VARCHAR(100) NOT NULL UNIQUE, 
    district_name VARCHAR(100) NOT NULL,
    center_manager VARCHAR(100) NOT NULL, 
    opening_date DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE tax_officer (
    officer_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    tax_center_id INT NOT NULL, 
    officer_name VARCHAR(100) NOT NULL, 
    officer_position VARCHAR(100) NOT NULL, 
    employment_date DATE NOT NULL DEFAULT CURRENT_DATE,
    FOREIGN KEY (tax_center_id) REFERENCES tax_center(tax_center_id)
);

CREATE TABLE tax_type (
    tax_type_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, 
    tax_type_name VARCHAR(100) NOT NULL, 
    tax_rate NUMERIC(5, 2) NOT NULL, 
    filing_frequency VARCHAR(50) NOT NULL, 
    effective_date DATE NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT chk_filing_frequency CHECK (filing_frequency IN ('Monthly', 'Quarterly', 'Annually'))
);

CREATE TABLE tax_registration (
    registration_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    taxpayer_id INT NOT NULL, 
    tax_type_id INT NOT NULL, 
    tax_center_id INT NOT NULL,
    registration_date DATE NOT NULL DEFAULT CURRENT_DATE, 
    FOREIGN KEY (taxpayer_id) REFERENCES taxpayer(taxpayer_id), 
    FOREIGN KEY (tax_type_id) REFERENCES tax_type(tax_type_id), 
    FOREIGN KEY (tax_center_id) REFERENCES tax_center(tax_center_id)
);

CREATE TABLE tax_period (
    tax_period_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, 
    tax_type_id INT NOT NULL, 
    period_start_date DATE NOT NULL, 
    period_end_date DATE NOT NULL, 
    filing_due_date DATE NOT NULL, 
    FOREIGN KEY (tax_type_id) REFERENCES tax_type(tax_type_id)
);

CREATE TABLE tax_declaration (
    declaration_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, 
    registration_id INT NOT NULL, 
    tax_period_id INT NOT NULL, 
    declaration_date DATE NOT NULL DEFAULT CURRENT_DATE, 
    declared_amount NUMERIC(15, 2) NOT NULL, 
    FOREIGN KEY (registration_id) REFERENCES tax_registration(registration_id), 
    FOREIGN KEY (tax_period_id) REFERENCES tax_period(tax_period_id)
);

CREATE TABLE tax_assessment (
    assessment_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, 
    declaration_id INT NOT NULL, 
    officer_id INT NOT NULL, 
    assessment_date DATE NOT NULL DEFAULT CURRENT_DATE, 
    assessment_amount NUMERIC(15, 2) NOT NULL, 
    FOREIGN KEY (declaration_id) REFERENCES tax_declaration(declaration_id), 
    FOREIGN KEY (officer_id) REFERENCES tax_officer(officer_id)
);

CREATE TABLE bank (
    bank_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, 
    bank_name VARCHAR(100) NOT NULL, 
    bank_code VARCHAR(20) NOT NULL UNIQUE, 
    branch_name VARCHAR(100) NOT NULL, 
    registration_date DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE tax_payment (
    payment_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, 
    assessment_id INT NOT NULL, 
    bank_id INT NOT NULL, 
    payment_date DATE NOT NULL DEFAULT CURRENT_DATE, 
    payment_amount NUMERIC(15, 2) NOT NULL,
    FOREIGN KEY (assessment_id) REFERENCES tax_assessment(assessment_id),
    FOREIGN KEY (bank_id) REFERENCES bank(bank_id)
);

CREATE TABLE penalty (
    penalty_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    assessment_id INT NOT NULL,
    penalty_type VARCHAR(100) NOT NULL,
    penalty_amount NUMERIC(15, 2) NOT NULL,
    penalty_date DATE NOT NULL DEFAULT CURRENT_DATE,
    FOREIGN KEY (assessment_id) REFERENCES tax_assessment(assessment_id),
    CONSTRAINT chk_penalty_amount CHECK (penalty_amount >= 0)
);

CREATE TABLE tax_audit (
    audit_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    taxpayer_id INT NOT NULL,
    officer_id INT NOT NULL,
    audit_start_date DATE NOT NULL DEFAULT CURRENT_DATE,
    audit_status VARCHAR(50) NOT NULL,
    FOREIGN KEY (taxpayer_id) REFERENCES taxpayer(taxpayer_id),
    FOREIGN KEY (officer_id) REFERENCES tax_officer(officer_id),
    CONSTRAINT chk_audit_status CHECK (audit_status IN ('Planned', 'Ongoing', 'Completed', 'Cancelled'))
);

CREATE TABLE audit_finding (
    finding_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    audit_id INT NOT NULL,
    tax_type_id INT NOT NULL,
    finding_amount NUMERIC(15, 2) NOT NULL,
    finding_date DATE NOT NULL DEFAULT CURRENT_DATE,
    FOREIGN KEY (audit_id) REFERENCES tax_audit(audit_id),
    FOREIGN KEY (tax_type_id) REFERENCES tax_type(tax_type_id),
    CONSTRAINT chk_finding_amount CHECK (finding_amount >= 0)
);

CREATE TABLE tax_refund (
    refund_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    taxpayer_id INT NOT NULL,
    payment_id INT NOT NULL,
    refund_amount NUMERIC(15, 2) NOT NULL,
    refund_date DATE NOT NULL DEFAULT CURRENT_DATE,
    FOREIGN KEY (taxpayer_id) REFERENCES taxpayer(taxpayer_id),
    FOREIGN KEY (payment_id) REFERENCES tax_payment(payment_id),
    CONSTRAINT chk_refund_amount CHECK (refund_amount > 0)
);

CREATE TABLE tax_objection (
    objection_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    assessment_id INT NOT NULL,
    taxpayer_id INT NOT NULL,
    objection_date DATE NOT NULL DEFAULT CURRENT_DATE,
    objection_status VARCHAR(50) NOT NULL,
    FOREIGN KEY (assessment_id) REFERENCES tax_assessment(assessment_id),
    FOREIGN KEY (taxpayer_id) REFERENCES taxpayer(taxpayer_id),
    CONSTRAINT chk_objection_status CHECK (objection_status IN ('Pending', 'Under Review', 'Approved', 'Rejected'))
);

CREATE TABLE enforcement_case (
    enforcement_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    taxpayer_id INT NOT NULL,
    officer_id INT NOT NULL,
    case_open_date DATE NOT NULL DEFAULT CURRENT_DATE,
    outstanding_amount NUMERIC(15, 2) NOT NULL,
    FOREIGN KEY (taxpayer_id) REFERENCES taxpayer(taxpayer_id),
    FOREIGN KEY (officer_id) REFERENCES tax_officer(officer_id),
    CONSTRAINT chk_outstanding_amount CHECK (outstanding_amount >= 0)
);

CREATE TABLE business (
    business_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    taxpayer_id INT NOT NULL,
    business_name VARCHAR(150) NOT NULL,
    business_sector VARCHAR(100) NOT NULL,
    opening_date DATE NOT NULL,
    FOREIGN KEY (taxpayer_id) REFERENCES taxpayer(taxpayer_id)
);

CREATE TABLE property (
    property_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    taxpayer_id INT NOT NULL,
    property_location VARCHAR(200) NOT NULL,
    property_value NUMERIC(15, 2) NOT NULL,
    registration_date DATE NOT NULL DEFAULT CURRENT_DATE,
    FOREIGN KEY (taxpayer_id) REFERENCES taxpayer(taxpayer_id),
    CONSTRAINT chk_property_value CHECK (property_value > 0)
);

CREATE TABLE vehicle (
    vehicle_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    taxpayer_id INT NOT NULL,
    plate_number VARCHAR(20) NOT NULL UNIQUE, 
    vehicle_value NUMERIC(15, 2) NOT NULL,
    registration_date DATE NOT NULL DEFAULT CURRENT_DATE,
    FOREIGN KEY (taxpayer_id) REFERENCES taxpayer(taxpayer_id),
    CONSTRAINT chk_vehicle_value CHECK (vehicle_value > 0)
);

CREATE TABLE revenue_target (
    target_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    tax_center_id INT NOT NULL,
    tax_type_id INT NOT NULL,
    target_year INT NOT NULL,
    target_amount NUMERIC(15, 2) NOT NULL,
    FOREIGN KEY (tax_center_id) REFERENCES tax_center(tax_center_id),
    FOREIGN KEY (tax_type_id) REFERENCES tax_type(tax_type_id),
    CONSTRAINT chk_target_year CHECK (target_year BETWEEN 2000 AND 2100),
    CONSTRAINT chk_target_amount CHECK (target_amount >= 0)
);

INSERT INTO taxpayer (taxpayer_tin, taxpayer_name, taxpayer_type, registration_date) VALUES
('100234567', 'Kigalicell Ltd', 'Company', '2020-01-15'),
('101765432', 'Jean Bosco Nkurunziza', 'Individual', '2021-03-22'),
('102890123', 'Inyange Industries', 'Company', '2018-06-10'),
('103456789', 'Marie Claire Uwineza', 'Individual', '2022-11-05'),
('104987654', 'Simba Supermarket', 'Company', '2019-04-18'),
('105111222', 'Eric Mugisha', 'Individual', '2023-02-28'),
('106333444', 'Akagera Aviation Ltd', 'Company', '2015-08-24'),
('107555666', 'Divine Mutoni', 'Individual', '2024-05-12'),
('108777888', 'Gisamenta Hospitality Group', 'Company', '2021-09-01'),
('109999000', 'Alphonse Twagiramungu', 'Individual', '2020-07-19');

INSERT INTO tax_center (center_name, district_name, center_manager, opening_date) VALUES
('Nyarugenge Large Taxpayers Office', 'Nyarugenge', 'Valens Mushimiyimana', '2010-01-01'),
('Gasabo Small Tax Center', 'Gasabo', 'Alice Umutoniwase', '2015-06-15'),
('Kicukiro Hub', 'Kicukiro', 'Emmanuel Rwigamba', '2016-09-01'),
('Rubavu Border Tax Post', 'Rubavu', 'Solange Umuhoza', '2012-04-20'),
('Musanze Regional Center', 'Musanze', 'Patrick Nsengiyumva', '2014-11-12'),
('Huye District Office', 'Huye', 'Charlotte Mukamurenzi', '2013-08-05'),
('Rwamagana Revenue Office', 'Rwamagana', 'Jean de Dieu Karangwa', '2017-02-18'),
('Nyagatare Center', 'Nyagatare', 'Agnes Uwera', '2019-10-01'),
('Rusizi Customs Port', 'Rusizi', 'Pierre Celestin Habimana', '2011-07-25'),
('Muhanga Business Center', 'Muhanga', 'Beata Nyirahabimana', '2018-05-30');

INSERT INTO tax_officer (tax_center_id, officer_name, officer_position, employment_date) VALUES
(1, 'Olivier Kwizera', 'Senior Tax Auditor', '2015-02-10'),
(2, 'Fiona Ishimwe', 'Tax Revenue Collector', '2019-08-01'),
(3, 'Claude Mukunzi', 'Customer Care Officer', '2021-01-15'),
(1, 'Liliane Uwase', 'Enforcement Officer', '2017-06-20'),
(4, 'Fabrice Munyaneza', 'Customs Inspector', '2014-03-05'),
(5, 'Grace Gakuba', 'Tax Compliance Officer', '2020-10-10'),
(6, 'Aimable Niyonsenga', 'Junior Auditor', '2022-04-01'),
(7, 'Sandrine Ineza', 'Data Analyst', '2023-09-15'),
(8, 'Thierry Hakizimana', 'Field Verification Officer', '2018-11-20'),
(9, 'Angelique Umumararungu', 'Border Control Officer', '2016-05-14');

INSERT INTO tax_type (tax_type_name, tax_rate, filing_frequency, effective_date) VALUES
('Value Added Tax (VAT)', 18.00, 'Monthly', '2001-01-01'),
('Corporate Income Tax (CIT)', 30.00, 'Annually', '2005-01-01'),
('Pay As You Earn (PAYE)', 30.00, 'Monthly', '2002-01-01'),
('Withholding Tax (WHT)', 15.00, 'Quarterly', '2006-01-01'),
('Excise Duty', 10.00, 'Monthly', '2004-03-15'),
('Property Tax', 1.00, 'Annually', '2019-01-01'),
('Trading License (Patente)', 0.00, 'Annually', '2012-01-01'),
('Capital Gains Tax', 5.00, 'Quarterly', '2023-01-01'),
('Motor Vehicle Infrastructure Tax', 12.00, 'Annually', '2021-06-01'),
('Environmental Tax', 2.00, 'Monthly', '2020-09-01');

INSERT INTO tax_registration (taxpayer_id, tax_type_id, tax_center_id, registration_date) VALUES
(1, 1, 1, '2020-01-20'),
(1, 2, 1, '2020-01-20'),
(2, 3, 2, '2021-04-01'),
(3, 1, 1, '2018-06-15'),
(3, 5, 1, '2018-06-15'),
(4, 3, 2, '2022-11-10'),
(5, 1, 3, '2019-05-01'),
(6, 6, 6, '2023-03-10'),
(7, 2, 1, '2015-09-01'),
(8, 7, 3, '2021-09-10');

INSERT INTO tax_period (tax_type_id, period_start_date, period_end_date, filing_due_date) VALUES
(1, '2026-01-01', '2026-01-31', '2026-02-15'),
(1, '2026-02-01', '2026-02-28', '2026-03-15'),
(2, '2025-01-01', '2025-12-31', '2026-03-31'),
(3, '2026-01-01', '2026-01-31', '2026-02-15'),
(4, '2025-10-01', '2025-12-31', '2026-01-15'),
(5, '2026-01-01', '2026-01-31', '2026-02-15'),
(6, '2025-01-01', '2025-12-31', '2025-12-31'),
(7, '2025-01-01', '2025-12-31', '2025-03-31'),
(8, '2025-10-01', '2025-12-31', '2026-01-15'),
(1, '2026-03-01', '2026-03-31', '2026-04-15');

INSERT INTO tax_declaration (registration_id, tax_period_id, declaration_date, declared_amount) VALUES
(1, 1, '2026-02-12', 4500000.00),
(3, 4, '2026-02-14', 320000.00),
(4, 1, '2026-02-10', 12500000.00),
(2, 3, '2026-03-28', 25000000.00),
(5, 5, '2026-02-15', 8500000.00),
(7, 1, '2026-02-14', 6200000.00),
(6, 4, '2026-02-15', 150000.00),
(9, 3, '2026-03-30', 45000000.00),
(8, 7, '2025-03-20', 75000.00),
(1, 2, '2026-03-14', 5100000.00);

INSERT INTO tax_assessment (declaration_id, officer_id, assessment_date, assessment_amount) VALUES
(1, 1, '2026-02-16', 4500000.00),
(2, 2, '2026-02-17', 320000.00),
(3, 1, '2026-02-18', 13200000.00), 
(4, 6, '2026-04-02', 25000000.00),
(5, 6, '2026-02-20', 8500000.00),
(6, 2, '2026-02-18', 6200000.00),
(7, 3, '2026-02-19', 150000.00),
(8, 1, '2026-04-05', 48000000.00), 
(9, 7, '2025-03-25', 75000.00),
(10, 8, '2026-03-18', 5100000.00);

INSERT INTO bank (bank_name, bank_code, branch_name, registration_date) VALUES
('Bank of Kigali', 'BKIGRW', 'Nyarugenge Branch', '2010-01-01'),
('I&M Bank Rwanda', 'BCRWRW', 'Kacyiru Branch', '2011-03-15'),
('Access Bank Rwanda', 'COMMRW', 'Remera Branch', '2013-07-22'),
('Equity Bank Rwanda', 'ECLWRW', 'Gisamenta Branch', '2012-11-05'),
('Cogebanque', 'COGERW', 'Centenary House', '2010-05-18'),
('Ecobank Rwanda', 'ECOWRW', 'Kigali Heights Branch', '2011-09-12'),
('BPR Bank Rwanda', 'BPMRRW', 'Muhanga Branch', '2010-02-25'),
('NCBA Bank Rwanda', 'NCBARW', 'Downtown Branch', '2018-08-14'),
('GTBank Rwanda', 'GTBRW', 'Kimironko Branch', '2014-10-30'),
('Urwego Bank', 'URWEGO', 'Nyabugogo Branch', '2015-04-02');

INSERT INTO tax_payment (assessment_id, bank_id, payment_date, payment_amount) VALUES
(1, 1, '2026-02-20', 4500000.00),
(2, 2, '2026-02-21', 320000.00),
(3, 1, '2026-02-25', 13200000.00),
(4, 4, '2026-04-10', 25000000.00),
(5, 5, '2026-02-22', 8500000.00),
(6, 6, '2026-02-22', 6200000.00),
(7, 7, '2026-02-24', 150000.00),
(8, 1, '2026-04-15', 48000000.00),
(9, 10, '2025-03-28', 75000.00),
(10, 3, '2026-03-25', 5100000.00);

INSERT INTO penalty (assessment_id, penalty_type, penalty_amount, penalty_date) VALUES
(3, 'Late Filing Penalty', 150000.00, '2026-02-20'),
(8, 'Under-declaration Penalty', 2400000.00, '2026-04-06'),
(1, 'Late Payment Interest', 45000.00, '2026-02-22'),
(5, 'Non-compliance Fine', 500000.00, '2026-02-25'),
(10, 'Late Filing Penalty', 100000.00, '2026-03-20'),
(2, 'Late Payment Interest', 12000.00, '2026-02-22'),
(4, 'Late Filing Penalty', 250000.00, '2026-04-12'),
(6, 'Under-declaration Penalty', 310000.00, '2026-02-20'),
(7, 'Late Payment Interest', 5000.00, '2026-02-26'),
(9, 'Late Filing Penalty', 15000.00, '2025-04-01');

INSERT INTO tax_audit (taxpayer_id, officer_id, audit_start_date, audit_status) VALUES
(1, 1, '2026-01-10', 'Completed'),
(3, 1, '2026-02-05', 'Completed'),
(5, 6, '2026-03-01', 'Ongoing'),
(7, 7, '2026-04-12', 'Ongoing'),
(9, 1, '2026-05-20', 'Planned'),
(2, 4, '2026-02-18', 'Completed'),
(4, 6, '2026-03-15', 'Ongoing'),
(6, 7, '2026-04-01', 'Planned'),
(8, 9, '2026-01-20', 'Completed'),
(10, 10, '2026-05-02', 'Ongoing');

INSERT INTO audit_finding (audit_id, tax_type_id, finding_amount, finding_date) VALUES
(1, 1, 1200000.00, '2026-01-25'),
(1, 2, 3500000.00, '2026-01-28'),
(2, 1, 750000.00, '2026-02-20'),
(3, 5, 2100000.00, '2026-03-15'),
(6, 3, 450000.00, '2026-03-02'),
(7, 1, 1800000.00, '2026-04-22'),
(8, 2, 5500000.00, '2026-02-10'),
(10, 6, 320000.00, '2026-05-18'),
(2, 2, 980000.00, '2026-02-22'),
(3, 1, 1300000.00, '2026-03-18');

INSERT INTO tax_refund (taxpayer_id, payment_id, refund_amount, refund_date) VALUES
(1, 1, 150000.00, '2026-03-01'),
(3, 3, 450000.00, '2026-03-10'),
(5, 5, 120000.00, '2026-03-05'),
(2, 2, 25000.00, '2026-03-02'),
(4, 4, 890000.00, '2026-04-20'),
(6, 7, 15000.00, '2026-03-12'),
(7, 6, 230000.00, '2026-03-04'),
(8, 8, 1400000.00, '2026-05-01'),
(9, 9, 8000.00, '2025-04-15'),
(10, 10, 190000.00, '2026-04-10');

INSERT INTO tax_objection (assessment_id, taxpayer_id, objection_date, objection_status) VALUES
(3, 3, '2026-02-22', 'Rejected'),
(8, 7, '2026-04-10', 'Under Review'),
(5, 5, '2026-02-25', 'Approved'),
(1, 1, '2026-02-18', 'Pending'),
(4, 1, '2026-04-05', 'Approved'),
(6, 4, '2026-02-20', 'Rejected'),
(10, 1, '2026-03-22', 'Under Review'),
(2, 2, '2026-02-20', 'Pending'),
(7, 6, '2026-02-22', 'Approved'),
(9, 8, '2025-03-28', 'Rejected');

INSERT INTO enforcement_case (taxpayer_id, officer_id, case_open_date, outstanding_amount) VALUES
(3, 4, '2026-03-01', 2550000.00),
(7, 4, '2026-05-01', 5400000.00),
(1, 1, '2026-04-15', 1050000.00),
(5, 6, '2026-03-20', 850000.00),
(9, 5, '2025-06-12', 4300000.00),
(2, 2, '2026-04-01', 120000.00),
(4, 4, '2026-05-10', 3100000.00),
(6, 6, '2026-03-14', 670000.00),
(8, 9, '2026-02-28', 1950000.00),
(10, 10, '2026-06-01', 89000.00);

INSERT INTO business (taxpayer_id, business_name, business_sector, opening_date) VALUES
(1, 'Kigalicell Tech Hub', 'Information Technology', '2020-02-01'),
(3, 'Inyange Milk Enterprise', 'Agro-processing', '2018-07-01'),
(5, 'Simba City Center Branch', 'Retail Trade', '2019-05-10'),
(7, 'Akagera Drone Logistics', 'Aviation & Transport', '2016-01-15'),
(9, 'Gisamenta Resto-Bar', 'Hospitality', '2021-10-01'),
(2, 'Bosco Construction Services', 'Construction', '2021-04-15'),
(4, 'Uwineza Fashion Boutique', 'Textiles', '2022-12-01'),
(6, 'Mugisha Electronics', 'Wholesale Trade', '2023-04-01'),
(8, 'Mutoni Consulting', 'Professional Services', '2024-06-01'),
(10, 'Twagiramungu Transport', 'Logistics', '2020-08-15');

INSERT INTO property (taxpayer_id, property_location, property_value, registration_date) VALUES
(1, 'KG 1323 a Street, Gasabo, Kigali', 150000000.00, '2020-03-12'),
(3, 'Prime Economic Zone, Masoro, Gasabo', 450000000.00, '2018-09-20'),
(5, 'KN 4 Ave, Nyarugenge, Kigali', 280000000.00, '2019-06-01'),
(9, 'KG 11 Ave, Gisamenta, Kicukiro', 190000000.00, '2021-10-15'),
(2, 'KK 270 St, Kicukiro, Kigali', 75000000.00, '2021-05-20'),
(4, 'RN 3 Rd, Rubavu, Western Province', 55000000.00, '2023-01-10'),
(6, 'MN 2 St, Musanze, Northern Province', 65000000.00, '2023-05-14'),
(7, 'Akagera Runway Complex, Kayonza', 320000000.00, '2015-10-01'),
(8, 'HU 4 Rd, Huye, Southern Province', 48000000.00, '2024-07-01'),
(10, 'RW 2 Rd, Rwamagana, Eastern Province', 42000000.00, '2020-09-18');

INSERT INTO vehicle (taxpayer_id, plate_number, vehicle_value, registration_date) VALUES
(1, 'RAA 101 A', 25000000.00, '2020-02-15'),
(3, 'RAB 202 B', 45000000.00, '2019-04-10'),
(7, 'RAC 303 C', 85000000.00, '2016-08-28'),
(10, 'RAD 404 D', 18000000.00, '2021-01-20'),
(2, 'RAE 505 E', 12000000.00, '2022-05-14'),
(4, 'RAF 606 F', 15000000.00, '2023-02-11'),
(5, 'RAG 707 G', 35000000.00, '2020-08-19'),
(6, 'RAH 808 H', 9000000.00, '2023-11-05'),
(8, 'RAI 909 I', 22000000.00, '2024-06-18'),
(9, 'RAJ 010 J', 28000000.00, '2022-03-30');

INSERT INTO revenue_target (tax_center_id, tax_type_id, target_year, target_amount) VALUES
(1, 1, 2026, 500000000.00),
(1, 2, 2026, 800000000.00),
(2, 3, 2026, 150000000.00),
(3, 1, 2026, 300000000.00),
(4, 5, 2026, 200000000.00),
(5, 1, 2026, 120000000.00),
(6, 6, 2026, 45000000.00),
(7, 7, 2026, 30000000.00),
(8, 2, 2026, 90000000.00),
(9, 5, 2026, 250000000.00);

SELECT 
    tp.taxpayer_tin, 
    tp.taxpayer_name, 
    tp.taxpayer_type, 
    tt.tax_type_name, 
    tt.filing_frequency, 
    tc.center_name, 
    tc.district_name,
    SUM(td.declared_amount) AS total_declared_amount,
    SUM(ta.assessment_amount) AS total_assessed_amount,
    SUM(tp_pay.payment_amount) AS total_payment_amount
FROM taxpayer tp
INNER JOIN tax_registration tr ON tp.taxpayer_id = tr.taxpayer_id
INNER JOIN tax_type tt ON tr.tax_type_id = tt.tax_type_id
INNER JOIN tax_center tc ON tr.tax_center_id = tc.tax_center_id
INNER JOIN tax_declaration td ON tr.registration_id = td.registration_id
INNER JOIN tax_assessment ta ON td.declaration_id = ta.declaration_id
LEFT JOIN tax_payment tp_pay ON ta.assessment_id = tp_pay.assessment_id
GROUP BY 
    tp.taxpayer_tin, 
    tp.taxpayer_name, 
    tp.taxpayer_type, 
    tt.tax_type_name, 
    tt.filing_frequency, 
    tc.center_name, 
    tc.district_name
HAVING SUM(ta.assessment_amount) > 1000000.00;

SELECT 
    tp.taxpayer_tin, 
    tp.taxpayer_name, 
    tp.registration_date AS taxpayer_registration_date, 
    tt.tax_type_name, 
    tr.registration_date AS tax_registration_date, 
    tc.center_name,
    COUNT(td.declaration_id) AS number_of_declarations,
    SUM(td.declared_amount) AS total_declared_amount
FROM taxpayer tp
INNER JOIN tax_registration tr ON tp.taxpayer_id = tr.taxpayer_id
INNER JOIN tax_type tt ON tr.tax_type_id = tt.tax_type_id
INNER JOIN tax_center tc ON tr.tax_center_id = tc.tax_center_id
LEFT JOIN tax_declaration td ON tr.registration_id = td.registration_id
GROUP BY 
    tp.taxpayer_tin, 
    tp.taxpayer_name, 
    tp.registration_date, 
    tt.tax_type_name, 
    tr.registration_date, 
    tc.center_name
HAVING COUNT(td.declaration_id) < 3;

SELECT 
    tt.tax_type_id, 
    tt.tax_type_name, 
    tt.filing_frequency,
    COUNT(DISTINCT tr.registration_id) AS number_of_registered_taxpayers,
    SUM(td.declared_amount) AS total_declared_amount,
    SUM(ta.assessment_amount) AS total_assessed_amount
FROM tax_registration tr
INNER JOIN tax_declaration td ON tr.registration_id = td.registration_id
INNER JOIN tax_assessment ta ON td.declaration_id = ta.declaration_id
RIGHT JOIN tax_type tt ON tr.tax_type_id = tt.tax_type_id
GROUP BY 
    tt.tax_type_id, 
    tt.tax_type_name, 
    tt.filing_frequency
HAVING SUM(td.declared_amount) < 5000000.00;

SELECT 
    tp.taxpayer_tin, 
    tp.taxpayer_name, 
    b.business_name, 
    b.business_sector, 
    tt.tax_type_name, 
    tc.center_name,
    SUM(td.declared_amount) AS total_declared_amount,
    SUM(ta.assessment_amount) AS total_assessed_amount,
    SUM(tpay.payment_amount) AS total_payment_amount,
    SUM(p.penalty_amount) AS total_penalty_amount
FROM taxpayer tp
INNER JOIN business b ON tp.taxpayer_id = b.taxpayer_id
INNER JOIN tax_registration tr ON tp.taxpayer_id = tr.taxpayer_id
INNER JOIN tax_type tt ON tr.tax_type_id = tt.tax_type_id
INNER JOIN tax_center tc ON tr.tax_center_id = tc.tax_center_id
INNER JOIN tax_declaration td ON tr.registration_id = td.registration_id
INNER JOIN tax_assessment ta ON td.declaration_id = ta.declaration_id
LEFT JOIN tax_payment tpay ON ta.assessment_id = tpay.assessment_id
LEFT JOIN penalty p ON ta.assessment_id = p.assessment_id
GROUP BY 
    tp.taxpayer_tin, 
    tp.taxpayer_name, 
    b.business_name, 
    b.business_sector, 
    tt.tax_type_name, 
    tc.center_name
HAVING SUM(ta.assessment_amount) > 10000000.00;

SELECT 
    tp.taxpayer_tin, 
    tp.taxpayer_name, 
    prop.property_location, 
    prop.property_value,
    COUNT(DISTINCT td.declaration_id) AS number_of_declarations,
    SUM(ta.assessment_amount) AS total_assessed_amount,
    SUM(tpay.payment_amount) AS total_payment_amount
FROM taxpayer tp
INNER JOIN property prop ON tp.taxpayer_id = prop.taxpayer_id
LEFT JOIN tax_registration tr ON tp.taxpayer_id = tr.taxpayer_id
LEFT JOIN tax_declaration td ON tr.registration_id = td.registration_id
LEFT JOIN tax_assessment ta ON td.declaration_id = ta.declaration_id
LEFT JOIN tax_payment tpay ON ta.assessment_id = tpay.assessment_id
GROUP BY 
    tp.taxpayer_tin, 
    tp.taxpayer_name, 
    prop.property_location, 
    prop.property_value
HAVING SUM(tpay.payment_amount) < SUM(ta.assessment_amount);

SELECT 
    tp.taxpayer_tin, 
    tp.taxpayer_name, 
    v.plate_number, 
    v.vehicle_value, 
    tt.tax_type_name,
    COUNT(DISTINCT td.declaration_id) AS number_of_declarations,
    SUM(td.declared_amount) AS total_declared_amount,
    SUM(ta.assessment_amount) AS total_assessed_amount,
    SUM(p.penalty_amount) AS total_penalties
FROM tax_registration tr
INNER JOIN tax_type tt ON tr.tax_type_id = tt.tax_type_id
LEFT JOIN tax_declaration td ON tr.registration_id = td.registration_id
LEFT JOIN tax_assessment ta ON td.declaration_id = ta.declaration_id
LEFT JOIN penalty p ON ta.assessment_id = p.assessment_id
INNER JOIN taxpayer tp ON tr.taxpayer_id = tp.taxpayer_id
RIGHT JOIN vehicle v ON tp.taxpayer_id = v.taxpayer_id
GROUP BY 
    tp.taxpayer_tin, 
    tp.taxpayer_name, 
    v.plate_number, 
    v.vehicle_value, 
    tt.tax_type_name
HAVING v.vehicle_value > 10000000.00;

SELECT 
    tp.taxpayer_tin, 
    tp.taxpayer_name, 
    tt.tax_type_name, 
    tper.period_start_date, 
    tper.period_end_date, 
    tper.filing_due_date,
    COUNT(DISTINCT td.declaration_id) AS number_of_declarations,
    SUM(td.declared_amount) AS total_declared_amount,
    SUM(ta.assessment_amount) AS total_assessed_amount,
    SUM(tpay.payment_amount) AS total_amount_paid,
    (SUM(ta.assessment_amount) - SUM(tpay.payment_amount)) AS outstanding_balance
FROM taxpayer tp
INNER JOIN tax_registration tr ON tp.taxpayer_id = tr.taxpayer_id
INNER JOIN tax_type tt ON tr.tax_type_id = tt.tax_type_id
INNER JOIN tax_period tper ON tt.tax_type_id = tper.tax_type_id
INNER JOIN tax_declaration td ON (tr.registration_id = td.registration_id AND tper.tax_period_id = td.tax_period_id)
INNER JOIN tax_assessment ta ON td.declaration_id = ta.declaration_id
LEFT JOIN tax_payment tpay ON ta.assessment_id = tpay.assessment_id
GROUP BY 
    tp.taxpayer_tin, 
    tp.taxpayer_name, 
    tt.tax_type_name, 
    tper.period_start_date, 
    tper.period_end_date, 
    tper.filing_due_date
HAVING (SUM(ta.assessment_amount) - SUM(tpay.payment_amount)) > 0;

SELECT 
    tp.taxpayer_tin, 
    tp.taxpayer_name, 
    taud.audit_status, 
    tofficer.officer_name, 
    tc.center_name, 
    tt.tax_type_name,
    COUNT(af.finding_id) AS number_of_audit_findings,
    SUM(af.finding_amount) AS total_finding_amount
FROM taxpayer tp
INNER JOIN tax_audit taud ON tp.taxpayer_id = taud.taxpayer_id
INNER JOIN tax_officer tofficer ON taud.officer_id = tofficer.officer_id
INNER JOIN tax_center tc ON tofficer.tax_center_id = tc.tax_center_id
LEFT JOIN audit_finding af ON taud.audit_id = af.audit_id
LEFT JOIN tax_type tt ON af.tax_type_id = tt.tax_type_id
GROUP BY 
    tp.taxpayer_tin, 
    tp.taxpayer_name, 
    taud.audit_status, 
    tofficer.officer_name, 
    tc.center_name, 
    tt.tax_type_name
HAVING SUM(af.finding_amount) > 2000000.00;

SELECT 
    tofficer.officer_id, 
    tofficer.officer_name, 
    tofficer.officer_position, 
    tc.center_name, 
    tc.district_name,
    COUNT(DISTINCT taud.audit_id) AS number_of_audits,
    SUM(af.finding_amount) AS total_audit_finding_amount,
    AVG(af.finding_amount) AS average_audit_finding_amount
FROM tax_audit taud
LEFT JOIN audit_finding af ON taud.audit_id = af.audit_id
INNER JOIN tax_officer tofficer ON taud.officer_id = tofficer.officer_id
INNER JOIN tax_center tc ON tofficer.tax_center_id = tc.tax_center_id
RIGHT JOIN tax_officer all_off ON tofficer.officer_id = all_off.officer_id
GROUP BY 
    tofficer.officer_id, 
    tofficer.officer_name, 
    tofficer.officer_position, 
    tc.center_name, 
    tc.district_name
HAVING AVG(af.finding_amount) > 500000.00;

SELECT 
    tp.taxpayer_tin, 
    tp.taxpayer_name, 
    ta.assessment_id, 
    ta.assessment_date, 
    ta.assessment_amount, 
    tobj.objection_status,
    SUM(tpay.payment_amount) AS total_payment_amount,
    SUM(p.penalty_amount) AS total_penalty_amount
FROM taxpayer tp
INNER JOIN tax_registration tr ON tp.taxpayer_id = tr.taxpayer_id
INNER JOIN tax_declaration td ON tr.registration_id = td.registration_id
INNER JOIN tax_assessment ta ON td.declaration_id = ta.declaration_id
INNER JOIN tax_objection tobj ON ta.assessment_id = tobj.assessment_id
INNER JOIN penalty p ON ta.assessment_id = p.assessment_id
LEFT JOIN tax_payment tpay ON ta.assessment_id = tpay.assessment_id
GROUP BY 
    tp.taxpayer_tin, 
    tp.taxpayer_name, 
    ta.assessment_id, 
    ta.assessment_date, 
    ta.assessment_amount, 
    tobj.objection_status
HAVING COUNT(tobj.objection_id) >= 1 AND SUM(p.penalty_amount) > 100000.00;

SELECT 
    tp.taxpayer_tin, 
    tp.taxpayer_name, 
    ta.assessment_id, 
    ta.assessment_amount,
    COUNT(tobj.objection_id) AS number_of_objections,
    SUM(tpay.payment_amount) AS total_payment_amount,
    (ta.assessment_amount - SUM(tpay.payment_amount)) AS outstanding_balance
FROM tax_assessment ta
INNER JOIN tax_declaration td ON ta.declaration_id = td.declaration_id
INNER JOIN tax_registration tr ON td.registration_id = tr.registration_id
INNER JOIN taxpayer tp ON tr.taxpayer_id = tp.taxpayer_id
LEFT JOIN tax_objection tobj ON ta.assessment_id = tobj.assessment_id
LEFT JOIN tax_payment tpay ON ta.assessment_id = tpay.assessment_id
GROUP BY 
    tp.taxpayer_tin, 
    tp.taxpayer_name, 
    ta.assessment_id, 
    ta.assessment_amount
HAVING (ta.assessment_amount - SUM(tpay.payment_amount)) > 500000.00;

SELECT 
    b.bank_id, 
    b.bank_name, 
    b.bank_code, 
    b.branch_name,
    COUNT(tpay.payment_id) AS number_of_payments,
    SUM(tpay.payment_amount) AS total_payment_amount,
    AVG(tpay.payment_amount) AS average_payment_amount,
    MAX(tpay.payment_amount) AS maximum_payment_amount,
    MIN(tpay.payment_amount) AS minimum_payment_amount
FROM tax_payment tpay
RIGHT JOIN bank b ON tpay.bank_id = b.bank_id
GROUP BY 
    b.bank_id, 
    b.bank_name, 
    b.bank_code, 
    b.branch_name
HAVING SUM(tpay.payment_amount) < 20000000.00;

SELECT 
    tp.taxpayer_tin, 
    tp.taxpayer_name, 
    tpay.payment_date, 
    b.bank_name, 
    tt.tax_type_name,
    COUNT(tpay.payment_id) AS number_of_payments,
    SUM(tpay.payment_amount) AS total_payment_amount,
    SUM(tref.refund_amount) AS total_refund_amount,
    (SUM(tpay.payment_amount) - SUM(tref.refund_amount)) AS net_revenue_collected
FROM taxpayer tp
INNER JOIN tax_registration tr ON tp.taxpayer_id = tr.taxpayer_id
INNER JOIN tax_type tt ON tr.tax_type_id = tt.tax_type_id
INNER JOIN tax_declaration td ON tr.registration_id = td.registration_id
INNER JOIN tax_assessment ta ON td.declaration_id = ta.declaration_id
INNER JOIN tax_payment tpay ON ta.assessment_id = tpay.assessment_id
INNER JOIN bank b ON tpay.bank_id = b.bank_id
LEFT JOIN tax_refund tref ON tpay.payment_id = tref.payment_id
GROUP BY 
    tp.taxpayer_tin, 
    tp.taxpayer_name, 
    tpay.payment_date, 
    b.bank_name, 
    tt.tax_type_name
HAVING (SUM(tpay.payment_amount) - SUM(tref.refund_amount)) > 1000000.00;

SELECT 
    tp.taxpayer_tin, 
    tp.taxpayer_name, 
    tpay.payment_id, 
    tpay.payment_amount, 
    tref.refund_amount, 
    tref.refund_date,
    ((SUM(tref.refund_amount) / SUM(tpay.payment_amount)) * 100) AS refund_percentage
FROM tax_payment tpay
INNER JOIN tax_assessment ta ON tpay.assessment_id = ta.assessment_id
INNER JOIN tax_declaration td ON ta.declaration_id = td.declaration_id
INNER JOIN tax_registration tr ON td.registration_id = tr.registration_id
INNER JOIN taxpayer tp ON tr.taxpayer_id = tp.taxpayer_id
LEFT JOIN tax_refund tref ON tpay.payment_id = tref.payment_id
GROUP BY 
    tp.taxpayer_tin, 
    tp.taxpayer_name, 
    tpay.payment_id, 
    tpay.payment_amount, 
    tref.refund_amount, 
    tref.refund_date
HAVING ((SUM(tref.refund_amount) / SUM(tpay.payment_amount)) * 100) > 10.00;

SELECT 
    tc.tax_center_id, 
    tc.center_name, 
    tc.district_name, 
    tc.center_manager, 
    tt.tax_type_name, 
    rt.target_year, 
    rt.target_amount,
    SUM(td.declared_amount) AS total_declared_amount,
    SUM(ta.assessment_amount) AS total_assessed_amount,
    SUM(tpay.payment_amount) AS total_revenue_collected
FROM tax_registration tr
INNER JOIN tax_declaration td ON tr.registration_id = td.registration_id
INNER JOIN tax_assessment ta ON td.declaration_id = ta.declaration_id
INNER JOIN tax_payment tpay ON ta.assessment_id = tpay.assessment_id
INNER JOIN tax_center tc ON tr.tax_center_id = tc.tax_center_id
INNER JOIN tax_type tt ON tr.tax_type_id = tt.tax_type_id
RIGHT JOIN revenue_target rt ON (tc.tax_center_id = rt.tax_center_id AND tt.tax_type_id = rt.tax_type_id)
GROUP BY 
    tc.tax_center_id, 
    tc.center_name, 
    tc.district_name, 
    tc.center_manager, 
    tt.tax_type_name, 
    rt.target_year, 
    rt.target_amount
HAVING SUM(tpay.payment_amount) < rt.target_amount;

SELECT 
    tofficer.officer_id, 
    tofficer.officer_name, 
    tofficer.officer_position, 
    tc.center_name,
    COUNT(DISTINCT ta.assessment_id) AS number_of_assessments,
    SUM(ta.assessment_amount) AS total_assessed_amount,
    COUNT(DISTINCT taud.audit_id) AS number_of_audits,
    SUM(af.finding_amount) AS total_audit_finding_amount,
    COUNT(DISTINCT ec.enforcement_id) AS number_of_enforcement_cases,
    SUM(ec.outstanding_amount) AS total_enforcement_outstanding_amount
FROM tax_officer tofficer
INNER JOIN tax_center tc ON tofficer.tax_center_id = tc.tax_center_id
INNER JOIN tax_assessment ta ON tofficer.officer_id = ta.officer_id
LEFT JOIN tax_audit taud ON tofficer.officer_id = taud.officer_id
LEFT JOIN audit_finding af ON taud.audit_id = af.audit_id
LEFT JOIN enforcement_case ec ON tofficer.officer_id = ec.officer_id
GROUP BY 
    tofficer.officer_id, 
    tofficer.officer_name, 
    tofficer.officer_position, 
    tc.center_name
HAVING COUNT(DISTINCT ta.assessment_id) > 5 AND SUM(ec.outstanding_amount) > 1000000.00;

SELECT 
    tp.taxpayer_tin, 
    tp.taxpayer_name,
    b_count.cnt AS number_of_businesses,
    p_count.cnt AS number_of_properties,
    v_count.cnt AS number_of_vehicles,
    p_val.val AS total_property_value,
    v_val.val AS total_vehicle_value,
    decl.cnt AS number_of_declarations,
    asm.val AS total_assessed_amount,
    pym.val AS total_payment_amount,
    rfd.val AS total_refund_amount
FROM taxpayer tp
LEFT JOIN (SELECT taxpayer_id, COUNT(*) AS cnt FROM business GROUP BY taxpayer_id) b_count ON tp.taxpayer_id = b_count.taxpayer_id
LEFT JOIN (SELECT taxpayer_id, COUNT(*) AS cnt FROM property GROUP BY taxpayer_id) p_count ON tp.taxpayer_id = p_count.taxpayer_id
LEFT JOIN (SELECT taxpayer_id, COUNT(*) AS cnt FROM vehicle GROUP BY taxpayer_id) v_count ON tp.taxpayer_id = v_count.taxpayer_id
LEFT JOIN (SELECT taxpayer_id, SUM(property_value) AS val FROM property GROUP BY taxpayer_id) p_val ON tp.taxpayer_id = p_val.taxpayer_id
LEFT JOIN (SELECT taxpayer_id, SUM(vehicle_value) AS val FROM vehicle GROUP BY taxpayer_id) v_val ON tp.taxpayer_id = v_val.taxpayer_id
LEFT JOIN (
    SELECT tr.taxpayer_id, COUNT(td.declaration_id) AS cnt 
    FROM tax_registration tr INNER JOIN tax_declaration td ON tr.registration_id = td.registration_id GROUP BY tr.taxpayer_id
) decl ON tp.taxpayer_id = decl.taxpayer_id
LEFT JOIN (
    SELECT tr.taxpayer_id, SUM(ta.assessment_amount) AS val 
    FROM tax_registration tr 
    INNER JOIN tax_declaration td ON tr.registration_id = td.registration_id 
    INNER JOIN tax_assessment ta ON td.declaration_id = ta.declaration_id GROUP BY tr.taxpayer_id
) asm ON tp.taxpayer_id = asm.taxpayer_id
LEFT JOIN (
    SELECT tr.taxpayer_id, SUM(tp_pay.payment_amount) AS val 
    FROM tax_registration tr 
    INNER JOIN tax_declaration td ON tr.registration_id = td.registration_id 
    INNER JOIN tax_assessment ta ON td.declaration_id = ta.declaration_id 
    INNER JOIN tax_payment tp_pay ON ta.assessment_id = tp_pay.assessment_id GROUP BY tr.taxpayer_id
) pym ON tp.taxpayer_id = pym.taxpayer_id
LEFT JOIN (SELECT taxpayer_id, SUM(refund_amount) AS val FROM tax_refund GROUP BY taxpayer_id) rfd ON tp.taxpayer_id = rfd.taxpayer_id
GROUP BY 
    tp.taxpayer_id, 
    tp.taxpayer_tin, 
    tp.taxpayer_name, 
    b_count.cnt, 
    p_count.cnt, 
    v_count.cnt, 
    p_val.val, 
    v_val.val, 
    decl.cnt, 
    asm.val, 
    pym.val, 
    rfd.val
HAVING (p_val.val + v_val.val) > 50000000.00;

SELECT 
    tp.taxpayer_tin, 
    tp.taxpayer_name, 
    b.business_sector,
    COUNT(DISTINCT b.business_id) AS number_of_businesses,
    p_count.cnt AS number_of_properties,
    v_count.cnt AS number_of_vehicles,
    decl.val AS total_declared_amount,
    asm.val AS total_assessed_amount,
    pym.val AS total_payment_amount,
    pen.val AS total_penalty_amount,
    aud.val AS total_audit_finding_amount
FROM taxpayer tp
INNER JOIN business b ON tp.taxpayer_id = b.taxpayer_id
LEFT JOIN (SELECT taxpayer_id, COUNT(*) AS cnt FROM property GROUP BY taxpayer_id) p_count ON tp.taxpayer_id = p_count.taxpayer_id
LEFT JOIN (SELECT taxpayer_id, COUNT(*) AS cnt FROM vehicle GROUP BY taxpayer_id) v_count ON tp.taxpayer_id = v_count.taxpayer_id
LEFT JOIN (
    SELECT tr.taxpayer_id, SUM(td.declared_amount) AS val 
    FROM tax_registration tr INNER JOIN tax_declaration td ON tr.registration_id = td.registration_id GROUP BY tr.taxpayer_id
) decl ON tp.taxpayer_id = decl.taxpayer_id
LEFT JOIN (
    SELECT tr.taxpayer_id, SUM(ta.assessment_amount) AS val 
    FROM tax_registration tr 
    INNER JOIN tax_declaration td ON tr.registration_id = td.registration_id 
    INNER JOIN tax_assessment ta ON td.declaration_id = ta.declaration_id GROUP BY tr.taxpayer_id
) asm ON tp.taxpayer_id = asm.taxpayer_id
LEFT JOIN (
    SELECT tr.taxpayer_id, SUM(tp_pay.payment_amount) AS val 
    FROM tax_registration tr 
    INNER JOIN tax_declaration td ON tr.registration_id = td.registration_id 
    INNER JOIN tax_assessment ta ON td.declaration_id = ta.declaration_id 
    INNER JOIN tax_payment tp_pay ON ta.assessment_id = tp_pay.assessment_id GROUP BY tr.taxpayer_id
) pym ON tp.taxpayer_id = pym.taxpayer_id
LEFT JOIN (
    SELECT tr.taxpayer_id, SUM(p.penalty_amount) AS val 
    FROM tax_registration tr 
    INNER JOIN tax_declaration td ON tr.registration_id = td.registration_id 
    INNER JOIN tax_assessment ta ON td.declaration_id = ta.declaration_id 
    INNER JOIN penalty p ON ta.assessment_id = p.assessment_id GROUP BY tr.taxpayer_id
) pen ON tp.taxpayer_id = pen.taxpayer_id
LEFT JOIN (
    SELECT taud.taxpayer_id, SUM(af.finding_amount) AS val 
    FROM tax_audit taud INNER JOIN audit_finding af ON taud.audit_id = af.audit_id GROUP BY taud.taxpayer_id
) aud ON tp.taxpayer_id = aud.taxpayer_id
GROUP BY 
    tp.taxpayer_id, 
    tp.taxpayer_tin, 
    tp.taxpayer_name, 
    b.business_sector, 
    p_count.cnt, 
    v_count.cnt, 
    decl.val, 
    asm.val, 
    pym.val, 
    pen.val, 
    aud.val
HAVING (p_count.cnt + v_count.cnt) > 1;

SELECT 
    tp.taxpayer_tin, 
    tp.taxpayer_name, 
    tt.tax_type_name, 
    tc.center_name,
    tper.period_start_date, 
    tper.period_end_date, 
    tper.filing_due_date,
    COUNT(td.declaration_id) AS number_of_late_declarations,
    SUM(td.declared_amount) AS total_declared_amount,
    SUM(ta.assessment_amount) AS total_assessed_amount,
    SUM(p.penalty_amount) AS total_penalty_amount,
    SUM(tpay.payment_amount) AS total_payment_amount
FROM taxpayer tp
INNER JOIN tax_registration tr ON tp.taxpayer_id = tr.taxpayer_id
INNER JOIN tax_type tt ON tr.tax_type_id = tt.tax_type_id
INNER JOIN tax_center tc ON tr.tax_center_id = tc.tax_center_id
INNER JOIN tax_period tper ON tt.tax_type_id = tper.tax_type_id
INNER JOIN tax_declaration td ON (tr.registration_id = td.registration_id AND tper.tax_period_id = td.tax_period_id)
INNER JOIN tax_assessment ta ON td.declaration_id = ta.declaration_id
LEFT JOIN penalty p ON ta.assessment_id = p.assessment_id
LEFT JOIN tax_payment tpay ON ta.assessment_id = tpay.assessment_id
WHERE td.declaration_date > tper.filing_due_date
GROUP BY 
    tp.taxpayer_tin, 
    tp.taxpayer_name, 
    tt.tax_type_name, 
    tc.center_name,
    tper.period_start_date, 
    tper.period_end_date, 
    tper.filing_due_date
HAVING COUNT(td.declaration_id) > 2;