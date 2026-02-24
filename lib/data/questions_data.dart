import '../models/department.dart';

// Pre-programmed answers - Ok, Not Okay, In Progress
const List<String> auditStatusFr = ['Ok', 'Not Okay', 'In Progress'];
const List<String> auditStatusEn = ['Ok', 'Not Okay', 'In Progress'];

// Old response types kept for reference but not used in new audit format
const List<String> ouiNonReponsesFr = ['Oui', 'Non', 'Partiellement', 'N/A'];
const List<String> ouiNonReponsesEn = ['Yes', 'No', 'Partially', 'N/A'];

const List<String> niveauSatisfactionFr = [
  'Très Satisfait',
  'Satisfait',
  'Neutre',
  'Insatisfait',
  'Très Insatisfait'
];
const List<String> niveauSatisfactionEn = [
  'Very Satisfied',
  'Satisfied',
  'Neutral',
  'Unsatisfied',
  'Very Unsatisfied'
];

const List<String> prioriteFr = ['Haute', 'Moyenne', 'Basse'];
const List<String> prioriteEn = ['High', 'Medium', 'Low'];

const List<String> frequenceFr = [
  'Jamais',
  'Rarement',
  'Parfois',
  'Souvent',
  'Toujours'
];
const List<String> frequenceEn = [
  'Never',
  'Rarely',
  'Sometimes',
  'Often',
  'Always'
];

// Updated departments from Excel file
const List<Department> departments = [
  Department(
    id: 'admin',
    nameFr: 'Admin',
    nameEn: 'Admin',
    icon: '📋',
    descriptionFr: 'Juridique et conformité légale',
    descriptionEn: 'Legal and statutory compliance',
  ),
  Department(
    id: 'ehs',
    nameFr: 'EHS',
    nameEn: 'EHS',
    icon: '🏥',
    descriptionFr: 'Environnement, Hygiène et Sécurité',
    descriptionEn: 'Environment, Health and Safety',
  ),
  Department(
    id: 'hr',
    nameFr: 'Ressources Humaines',
    nameEn: 'Human Resource',
    icon: '👥',
    descriptionFr: 'Gestion des ressources humaines',
    descriptionEn: 'Human resources management',
  ),
  Department(
    id: 'maintenance',
    nameFr: 'Maintenance',
    nameEn: 'Maintenance',
    icon: '🔧',
    descriptionFr: 'Entretien des équipements',
    descriptionEn: 'Equipment maintenance',
  ),
  Department(
    id: 'merchandising',
    nameFr: 'Merchandising',
    nameEn: 'Merchandising',
    icon: '📦',
    descriptionFr: 'Approvisionnement et fournisseurs',
    descriptionEn: 'Supply and suppliers',
  ),
  Department(
    id: 'security',
    nameFr: 'Sécurité',
    nameEn: 'Security',
    icon: '🔒',
    descriptionFr: 'Sécurité et surveillance',
    descriptionEn: 'Security and surveillance',
  ),
];

Map<String, List<Question>> getQuestionsByDepartment(String departmentId) {
  switch (departmentId) {
    case 'admin':
      return _adminQuestions;
    case 'ehs':
      return _ehsQuestions;
    case 'hr':
      return _hrQuestions;
    case 'maintenance':
      return _maintenanceQuestions;
    case 'merchandising':
      return _merchandisingQuestions;
    case 'security':
      return _securityQuestions;
    default:
      return {};
  }
}

// Questions for Admin Department
final Map<String, List<Question>> _adminQuestions = {
  'admin': [
    Question(
      id: 'admin_1',
      textFr: 'Legal & Statutory Register Management',
      textEn: 'Legal & Statutory Register Management',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'admin_2',
      textFr: 'Workplace Regulations & Internal Rules Approval',
      textEn: 'Workplace Regulations & Internal Rules Approval',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'admin_3',
      textFr: 'Regulatory Change Monitoring',
      textEn: 'Regulatory Change Monitoring',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'admin_4',
      textFr: 'Environmental Legal Compliance & Permits',
      textEn: 'Environmental Legal Compliance & Permits',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
  ],
};

// Questions for EHS Department
final Map<String, List<Question>> _ehsQuestions = {
  'ehs': [
    Question(
      id: 'ehs_1',
      textFr: 'Internal Audit & Monitoring Program',
      textEn: 'Internal Audit & Monitoring Program',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'ehs_2',
      textFr: 'H&S Policy, Roles & Responsibilities',
      textEn: 'H&S Policy, Roles & Responsibilities',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'ehs_3',
      textFr: 'H&S Risk Assessment & Controls',
      textEn: 'H&S Risk Assessment & Controls',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'ehs_4',
      textFr: 'H&S Committee & Worker Participation',
      textEn: 'H&S Committee & Worker Participation',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'ehs_5',
      textFr: 'Incident/Accident Reporting & Investigation',
      textEn: 'Incident/Accident Reporting & Investigation',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'ehs_6',
      textFr: 'First Aid & Medical Provision',
      textEn: 'First Aid & Medical Provision',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'ehs_7',
      textFr: 'Emergency Preparedness & Evacuation',
      textEn: 'Emergency Preparedness & Evacuation',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'ehs_8',
      textFr: 'Means of Egress & Exit Accessibility',
      textEn: 'Means of Egress & Exit Accessibility',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'ehs_9',
      textFr: 'Chemical Safety (SDS, Labeling, Storage)',
      textEn: 'Chemical Safety (SDS, Labeling, Storage)',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'ehs_10',
      textFr: 'PPE Provision & Enforcement',
      textEn: 'PPE Provision & Enforcement',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'ehs_11',
      textFr: 'Housekeeping, Slips/Trips/Falls Control',
      textEn: 'Housekeeping, Slips/Trips/Falls Control',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'ehs_12',
      textFr: 'Sanitation, Toilets & Hygiene Facilities',
      textEn: 'Sanitation, Toilets & Hygiene Facilities',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'ehs_13',
      textFr: 'Canteen / Food Safety Management',
      textEn: 'Canteen / Food Safety Management',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'ehs_14',
      textFr: 'Ergonomics & Repetitive Motion Controls',
      textEn: 'Ergonomics & Repetitive Motion Controls',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'ehs_15',
      textFr: 'Worker H&S Training & Induction',
      textEn: 'Worker H&S Training & Induction',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'ehs_16',
      textFr: 'Contractor Safety Management',
      textEn: 'Contractor Safety Management',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'ehs_17',
      textFr: 'Environmental Policy & Endorsement',
      textEn: 'Environmental Policy & Endorsement',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'ehs_18',
      textFr: 'Environmental Aspect/Impact Risk Assessment',
      textEn: 'Environmental Aspect/Impact Risk Assessment',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'ehs_19',
      textFr: 'Waste Segregation, Storage & Disposal',
      textEn: 'Waste Segregation, Storage & Disposal',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'ehs_20',
      textFr: 'Chemical Environmental Controls',
      textEn: 'Chemical Environmental Controls',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'ehs_21',
      textFr: 'Environmental Incident & Near-Miss Learning',
      textEn: 'Environmental Incident & Near-Miss Learning',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'ehs_22',
      textFr: 'Stakeholder & Client Environmental Requirements',
      textEn: 'Stakeholder & Client Environmental Requirements',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'ehs_23',
      textFr: 'Security Risk Assessment',
      textEn: 'Security Risk Assessment',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'ehs_24',
      textFr: 'GHG Reduction Targets & Tracking',
      textEn: 'GHG Reduction Targets & Tracking',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'ehs_25',
      textFr: 'Fire Safety Equipment Management',
      textEn: 'Fire Safety Equipment Management',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'ehs_26',
      textFr: 'Ventilation, Lighting & Thermal Comfort',
      textEn: 'Ventilation, Lighting & Thermal Comfort',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'ehs_27',
      textFr: 'Air Emissions Monitoring & Control',
      textEn: 'Air Emissions Monitoring & Control',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
  ],
};

// Questions for HR Department
final Map<String, List<Question>> _hrQuestions = {
  'hr': [
    Question(
      id: 'hr_1',
      textFr: 'WHAP / Excessive Hours Action Plan',
      textEn: 'WHAP / Excessive Hours Action Plan',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'hr_2',
      textFr: 'Non-Retaliation & Speak-Up Protection',
      textEn: 'Non-Retaliation & Speak-Up Protection',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'hr_3',
      textFr: 'Modern Slavery / Forced Labour Policy & Training',
      textEn: 'Modern Slavery / Forced Labour Policy & Training',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'hr_4',
      textFr: 'Recruitment Fees & Deposit Prohibition',
      textEn: 'Recruitment Fees & Deposit Prohibition',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'hr_5',
      textFr: 'Identity Document Handling',
      textEn: 'Identity Document Handling',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'hr_6',
      textFr: 'Freedom of Movement & No Coercion',
      textEn: 'Freedom of Movement & No Coercion',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'hr_7',
      textFr: 'Contracts Transparency & Language',
      textEn: 'Contracts Transparency & Language',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'hr_8',
      textFr: 'Right-to-Work / Immigration Compliance',
      textEn: 'Right-to-Work / Immigration Compliance',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'hr_9',
      textFr: 'Loans & Advances Without Bondage',
      textEn: 'Loans & Advances Without Bondage',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'hr_10',
      textFr: 'Child Labour Prohibition Policy & Training',
      textEn: 'Child Labour Prohibition Policy & Training',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'hr_11',
      textFr: 'Age Verification & Authenticity Checks',
      textEn: 'Age Verification & Authenticity Checks',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'hr_12',
      textFr: 'Anti-Harassment & Abuse Policy',
      textEn: 'Anti-Harassment & Abuse Policy',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'hr_13',
      textFr: 'Disciplinary Procedure & Progressive Discipline',
      textEn: 'Disciplinary Procedure & Progressive Discipline',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'hr_14',
      textFr: 'Grievance & Investigation Handling',
      textEn: 'Grievance & Investigation Handling',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'hr_15',
      textFr: 'Wage Structure & Minimum Wage Compliance',
      textEn: 'Wage Structure & Minimum Wage Compliance',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'hr_16',
      textFr: 'Payslip Transparency & Wage Communication',
      textEn: 'Payslip Transparency & Wage Communication',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'hr_17',
      textFr: 'Overtime Premium Calculation',
      textEn: 'Overtime Premium Calculation',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'hr_18',
      textFr: 'Social Insurance & Statutory Benefits',
      textEn: 'Social Insurance & Statutory Benefits',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'hr_19',
      textFr: 'Leave Entitlements & Records',
      textEn: 'Leave Entitlements & Records',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'hr_20',
      textFr: 'Termination, Severance & Final Settlement',
      textEn: 'Termination, Severance & Final Settlement',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'hr_21',
      textFr: 'Breaks & Meal Period Compliance',
      textEn: 'Breaks & Meal Period Compliance',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'hr_22',
      textFr: 'Equal Opportunity & Non-Discrimination Policy',
      textEn: 'Equal Opportunity & Non-Discrimination Policy',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'hr_23',
      textFr: 'Maternity Protection & Non-Discrimination',
      textEn: 'Maternity Protection & Non-Discrimination',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'hr_24',
      textFr: 'Anti-Sexual Harassment & Gender-Based Violence Controls',
      textEn: 'Anti-Sexual Harassment & Gender-Based Violence Controls',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'hr_25',
      textFr: 'Freedom of Association Policy',
      textEn: 'Freedom of Association Policy',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'hr_26',
      textFr: 'Worker Committee / Union Engagement',
      textEn: 'Worker Committee / Union Engagement',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'hr_27',
      textFr: 'Business Ethics Policy (Anti-Bribery)',
      textEn: 'Business Ethics Policy (Anti-Bribery)',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'hr_28',
      textFr: 'Recruitment & Hiring Controls',
      textEn: 'Recruitment & Hiring Controls',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'hr_29',
      textFr: 'Timekeeping & Attendance Integrity',
      textEn: 'Timekeeping & Attendance Integrity',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'hr_30',
      textFr: 'Overtime Planning & Pre-Approval',
      textEn: 'Overtime Planning & Pre-Approval',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'hr_31',
      textFr: 'Collective Bargaining Agreement Management',
      textEn: 'Collective Bargaining Agreement Management',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
  ],
};

// Questions for Maintenance Department
final Map<String, List<Question>> _maintenanceQuestions = {
  'maintenance': [
    Question(
      id: 'mnt_1',
      textFr: 'Machine Safety & Guarding',
      textEn: 'Machine Safety & Guarding',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'mnt_2',
      textFr: 'Compressed Air / Boiler / Generator Room Safety',
      textEn: 'Compressed Air / Boiler / Generator Room Safety',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'mnt_3',
      textFr: 'Sanitation, Toilets & Hygiene Facilities',
      textEn: 'Sanitation, Toilets & Hygiene Facilities',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'mnt_4',
      textFr: 'RO Water Usage',
      textEn: 'RO Water Usage',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'mnt_5',
      textFr: 'Energy Monitoring & Management',
      textEn: 'Energy Monitoring & Management',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'mnt_6',
      textFr: 'Water Use & Wastewater Management',
      textEn: 'Water Use & Wastewater Management',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'mnt_7',
      textFr: 'Air Emissions Monitoring & Control',
      textEn: 'Air Emissions Monitoring & Control',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
  ],
};

// Questions for Merchandising Department
final Map<String, List<Question>> _merchandisingQuestions = {
  'merchandising': [
    Question(
      id: 'merch_1',
      textFr: 'Subcontracting Control & Disclosure',
      textEn: 'Subcontracting Control & Disclosure',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'merch_2',
      textFr: 'Supplier Communication of Compliance Expectations',
      textEn: 'Supplier Communication of Compliance Expectations',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'merch_3',
      textFr: 'Labour Broker / Agent Due Diligence',
      textEn: 'Labour Broker / Agent Due Diligence',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'merch_4',
      textFr: 'Customs Compliance Program',
      textEn: 'Customs Compliance Program',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'merch_5',
      textFr: 'Country of Origin & Product Traceability',
      textEn: 'Country of Origin & Product Traceability',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'merch_6',
      textFr: 'Procedural Security for Shipping',
      textEn: 'Procedural Security for Shipping',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'merch_7',
      textFr: 'Anti-Corruption in Customs Processes',
      textEn: 'Anti-Corruption in Customs Processes',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
  ],
};

// Questions for Security Department
final Map<String, List<Question>> _securityQuestions = {
  'security': [
    Question(
      id: 'sec_1',
      textFr: 'Security Governance (Vision & Responsibility)',
      textEn: 'Security Governance (Vision & Responsibility)',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'sec_2',
      textFr: 'Perimeter & Physical Access Controls',
      textEn: 'Perimeter & Physical Access Controls',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'sec_3',
      textFr: 'Visitor Management & Log Integrity',
      textEn: 'Visitor Management & Log Integrity',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'sec_4',
      textFr: 'CCTV & Surveillance Management',
      textEn: 'CCTV & Surveillance Management',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'sec_5',
      textFr: 'Warehouse & Finished Goods Security',
      textEn: 'Warehouse & Finished Goods Security',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'sec_6',
      textFr: 'Seal Security (Containers/Trucks)',
      textEn: 'Seal Security (Containers/Trucks)',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
    Question(
      id: 'sec_7',
      textFr: 'Agricultural / Contraband Risk Controls',
      textEn: 'Agricultural / Contraband Risk Controls',
      type: QuestionType.singleChoice,
      predefinedAnswersFr: auditStatusFr,
      predefinedAnswersEn: auditStatusEn,
    ),
  ],
};
