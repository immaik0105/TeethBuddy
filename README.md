 TeethBuddy Decentralized Teething Symptom Tracker & Marketplace

A blockchainbased smart contract platform for tracking baby teething symptoms and connecting families with natural relief products through a decentralized marketplace on the Stacks blockchain using Clarity.

 Overview

TeethBuddy leverages blockchain technology to create a transparent, immutable record system for teething symptom tracking while enabling a communitydriven marketplace for natural relief products. Parents can track their baby's teething journey, discover proven relief solutions, and share product reviews with other families.

 Features

 Symptom Tracking: Record teething symptoms with severity levels, relief methods, and realtime status updates
 Baby Profiles: Create personalized profiles for each baby with age tracking and symptom history
 Relief Product Marketplace: Discover and review natural teething relief products from verified sellers
 Community Reviews: Rate products (15 stars) and share detailed experiences with other parents
 Relief Solutions Library: Access admincurated database of symptom solutions with effectiveness scores
 Symptom Resolution: Mark symptoms as resolved to track effectiveness of treatments
 OnChain Records: Immutable, auditable history of all symptom records and marketplace activities

 Smart Contract Functions

 ReadOnly Functions

getsymptomrecord (user: principal, symptomid: uint) → response
 Retrieves a specific symptom record for a user
 Returns symptom type, severity (110), recorded date, relief method used, and status

getuserprofile (user: principal) → response
 Gets the user's baby profile and teething tracking summary
 Returns baby name, age in months, total symptoms recorded, and creation date

getproductdetails (productid: uint) → response
 Retrieves marketplace product information
 Returns product name, category, price in cents, average rating, total reviews, and active status

getproductreview (user: principal, productid: uint) → response
 Gets a specific user's review of a product
 Returns rating (15), review text, and review submission date

getsolutiondetails (solutionid: uint) → response
 Retrieves relief solution details from the database
 Returns solution name, description, effectiveness score (0100), and active status

getsymptomcounter () → response
 Gets total number of symptoms recorded in the system

getproductcounter () → response
 Gets total number of relief products in the marketplace

getsolutioncounter () → response
 Gets total number of symptom solutions in the database

 Public Functions

recordsymptom (symptomtype: (stringascii 50), severity: uint, reliefmethod: (stringascii 100)) → response
 Records a new teething symptom for the calling user
 Severity must be 110, automatically initializes user profile if needed
 Returns the symptom ID for future reference
 Validates severity range before recording

updateuserprofile (babyname: (stringascii 50), agemonths: uint) → response
 Updates or creates a baby profile with name and current age
 Preserves existing symptom count if profile already exists
 Returns true on successful update

createreliefproduct (productname: (stringascii 50), category: (stringascii 30), pricecents: uint) → response
 Creates a new relief product in the marketplace (adminonly)
 Initializes product with zero reviews and rating
 Returns the product ID for marketplace reference

reviewproduct (productid: uint, rating: uint, reviewtext: (stringascii 200)) → response
 Submits a product review with 15 star rating
 Updates product's average rating and review count
 Validates rating is between 15 before processing
 Returns true on successful review submission

addsymptomsolution (solutionname: (stringascii 50), description: (stringascii 150), effectivenessscore: uint) → response
 Adds new solution to the symptom solutions database (adminonly)
 Effectiveness score must be 0100
 Returns the solution ID for reference

deactivateproduct (productid: uint) → response
 Deactivates a marketplace product (adminonly)
 Preserves historical data without deletion
 Returns true on successful deactivation

deactivatesolution (solutionid: uint) → response
 Deactivates a symptom solution (adminonly)
 Maintains historical records while marking as inactive
 Returns true on successful deactivation

marksymptomresolved (symptomid: uint) → response
 Marks a symptom as resolved by the symptom owner
 Updates status from "recorded" to "resolved"
 Returns true on successful status update

 Error Codes

 Code  Description 

 100  Unauthorized: Only contract owner can perform this action 
 101  Not Found: Symptom record, user profile, product, or solution does not exist 
 102  Invalid Input: Severity score out of range (110) or effectiveness score exceeds 100 
 103  Already Exists: Duplicate record exists for this entity 
 104  Invalid Rating: Product rating must be between 15 stars 

 Data Structures

 Symptom Records
 symptomtype: Description of the teething symptom
 severity: Pain/discomfort level (110 scale)
 recordeddate: Block height when symptom was recorded
 reliefmethod: Description of relief method attempted
 status: Current status (recorded, resolved, pending)

 User Profiles
 babyname: Name of the baby
 agemonths: Current age in months
 totalsymptoms: Cumulative count of recorded symptoms
 createdat: Profile creation timestamp

 Relief Products
 productname: Name of the relief product
 category: Product category (teething ring, gel, toy, etc.)
 pricecents: Price in US cents
 rating: Average rating from community reviews
 totalreviews: Number of reviews submitted
 seller: Principal of the product seller
 active: Whether the product is available in marketplace

 Product Reviews
 rating: Star rating (15)
 reviewtext: Detailed review content
 reviewdate: When the review was submitted

 Symptom Solutions
 solutionname: Name of the relief solution
 description: Description of the solution method
 effectivenessscore: Effectiveness rating (0100)
 active: Whether the solution is available in the database

 Usage Examples

clarity
;; Record a teething symptom
(contractcall? .teethbuddy recordsymptom "swollen gums" u7 "applied teething ring")

;; Get user's symptom history
(contractcall? .teethbuddy getsymptomrecord txsender u0)

;; Update baby profile
(contractcall? .teethbuddy updateuserprofile "Emma" u6)

;; Retrieve baby profile
(contractcall? .teethbuddy getuserprofile txsender)

;; Get marketplace product
(contractcall? .teethbuddy getproductdetails u0)

;; Review a relief product
(contractcall? .teethbuddy reviewproduct u0 u5 "Great product, baby loved it!")

;; Mark symptom as resolved
(contractcall? .teethbuddy marksymptomresolved u0)

;; Admin: Create new relief product
(contractcall? .teethbuddy createreliefproduct "Silicone Teething Ring" "ring" u1500)

;; Admin: Add symptom solution
(contractcall? .teethbuddy addsymptomsolution "Cold Teething Ring" "Chill ring in freezer before use" u85)


 Deployment

1. Clone the repository
2. Run clarinet check to validate the contract syntax and types
3. Run clarinet test to execute the test suite
4. Deploy to Stacks testnet or mainnet using clarinet deployment

 Security Considerations

 All user records are tied to principals for access control and privacy
 Administrative functions restricted to contract owner only
 Severity ratings and product ratings validated before storage
 Onchain immutability provides complete audit trail for transparency
 Product and solution deactivation maintains historical records

 Use Cases

For Parents: Track baby's teething symptoms, discover relief products, and learn from community experiences

For Sellers: List natural relief products and reach families seeking proven solutions

For Healthcare Providers: Reference communitysourced symptom data and relief effectiveness

For Researchers: Access anonymized, immutable symptom and relief outcome data

 Future Enhancements

 Natural remedy ratings and effectiveness tracking
 Healthcare provider verification system
 Insurancebacked relief product recommendations
 Predictive symptom pattern analysis
 Multibaby profile management per user

 License

MIT

 Support

For issues, questions, or contributions, please open an issue in the repository.