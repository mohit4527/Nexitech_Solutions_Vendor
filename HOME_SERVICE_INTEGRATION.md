# 🏠 HOME SERVICE INTEGRATION GUIDE

## 📌 OVERVIEW

This document provides complete implementation details for **Home Service** feature in the Vendor App.

---

## ✅ **WHAT'S ALREADY IMPLEMENTED**

### 1. **Vendor Profile**
- ✅ `acceptsHomeService` field in VendorProfile model
- ✅ Toggle button in shop setup during onboarding
- ✅ Home Services screen (shows only if vendor enables home service)

### 2. **Service Model**
- ✅ `isHomeService` field in Service model
- ✅ Services can be marked as available for home service

### 3. **Booking Model** (✅ UPDATED)
- ✅ `isHomeService` - Boolean field to identify home service booking
- ✅ `homeServiceAddress` - Customer's home address
- ✅ `latitude` & `longitude` - Location coordinates
- ✅ `travelDistance` - Distance in km
- ✅ `additionalCharges` - Extra charges for travel
- ✅ `scheduledTime` - Specific scheduled time

### 4. **UI Components**
- ✅ Home Service Badge in booking list
- ✅ Complete Home Service Card in booking details
- ✅ Map navigation button
- ✅ Travel distance & charges display

---

## 🔧 **BACKEND API REQUIREMENTS**

### **1. BOOKING API STRUCTURE**

#### **Single API Endpoint** (Recommended)
Use the same booking API with additional fields:

**Endpoint:** `GET /api/bookings?salonId={salonId}`

**Response Format:**
```json
{
  "success": true,
  "bookings": [
    {
      "_id": "booking123",
      "customerId": "user456",
      "customerName": "Priya Sharma",
      "customerMobile": "9876543210",
      "salonId": "salon789",
      "serviceIds": ["service1"],
      "date": "2024-12-15",
      "timeSlot": "10:00 AM",
      "amount": 500,
      "status": "pending",
      
      // 🏠 HOME SERVICE FIELDS
      "isHomeService": true,                    // ✅ Required
      "homeServiceAddress": "123, ABC Colony, Mumbai - 400001",
      "customerLocation": {
        "lat": 19.0760,
        "lng": 72.8777,
        "address": "123, ABC Colony, Mumbai"
      },
      "travelDistance": 5.2,                    // km
      "additionalCharges": 100,                 // ₹
      "scheduledTime": "2024-12-15T10:00:00Z"
    },
    {
      "_id": "booking456",
      "customerId": "user789",
      "customerName": "Raj Kumar",
      "salonId": "salon789",
      // ...other fields
      
      // 🏪 SHOP SERVICE (Default)
      "isHomeService": false,                   // Shop booking
      // No home service fields needed
    }
  ]
}
```

### **2. KEY FIELDS EXPLANATION**

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `isHomeService` | Boolean | ✅ Yes | `true` = Home Service, `false` = Shop Service |
| `homeServiceAddress` | String | If home service | Full customer address |
| `customerLocation` | Object | Optional | GPS coordinates & address |
| `customerLocation.lat` | Number | Optional | Latitude |
| `customerLocation.lng` | Number | Optional | Longitude |
| `travelDistance` | Number | Optional | Distance in kilometers |
| `additionalCharges` | Number | Optional | Extra charges for travel (₹) |
| `scheduledTime` | String (ISO) | Optional | Specific appointment time |

### **3. FILTERING BOOKINGS**

Vendor can filter bookings by type:

```
GET /api/bookings?salonId={salonId}&isHomeService=true   // Only home service bookings
GET /api/bookings?salonId={salonId}&isHomeService=false  // Only shop bookings
GET /api/bookings?salonId={salonId}                      // All bookings
```

---

## 👤 **USER APP REQUIREMENTS**

### **1. User Booking Flow**

#### **Step 1: Service Selection**
- User selects a service
- Check if `service.isHomeService == true`
- If yes, show "Book at Shop" OR "Book at Home" option

#### **Step 2: Home Service Booking**
If user selects "Book at Home":

```dart
// User App - Booking Request
{
  "salonId": "salon123",
  "serviceIds": ["service1", "service2"],
  "date": "2024-12-15",
  "timeSlot": "10:00 AM",
  
  // 🏠 HOME SERVICE DATA
  "isHomeService": true,
  "homeServiceAddress": "123, ABC Colony, Sector 5, Mumbai - 400001",
  "customerLocation": {
    "lat": 19.0760,
    "lng": 72.8777
  }
}
```

#### **Step 3: Backend Calculates**
Backend should:
1. Calculate distance from salon to customer location
2. Calculate additional charges based on distance
3. Add to total amount
4. Save booking with all fields

**Example Calculation:**
```javascript
// Backend pseudo-code
const salonLocation = { lat: 19.0800, lng: 72.8800 };
const customerLocation = { lat: 19.0760, lng: 72.8777 };

const distance = calculateDistance(salonLocation, customerLocation); // 5.2 km
const additionalCharges = calculateCharges(distance); // ₹100 (₹20/km * 5km)
const totalAmount = servicePrice + additionalCharges; // ₹500 + ₹100 = ₹600

// Save booking
booking = {
  ...bookingData,
  isHomeService: true,
  travelDistance: distance,
  additionalCharges: additionalCharges,
  totalAmount: totalAmount
};
```

---

## 📱 **VENDOR APP - HOW IT WORKS**

### **1. Dashboard**
- Shows toggle for "Home Service" if vendor enabled it during shop setup
- Vendor can enable/disable home service anytime

### **2. Bookings List**
- All bookings shown together
- Home service bookings have green "HOME" badge
- Can filter by type if needed in future

### **3. Booking Details**
- Shop bookings: Normal details
- Home service bookings: 
  - Green "HOME SERVICE" badge at top
  - Customer address prominently displayed
  - Travel distance shown
  - Additional charges highlighted
  - "Open in Maps" button for navigation

### **4. Accept/Reject Flow**
Same as regular bookings:
- Vendor sees all details
- Can accept or reject
- If accepted, navigate to customer location using Maps

---

## 🎯 **IMPLEMENTATION CHECKLIST**

### **Backend Tasks**
- [ ] Add `isHomeService` field to Booking schema (Boolean, default: false)
- [ ] Add `homeServiceAddress` field (String, optional)
- [ ] Add `customerLocation` object (lat, lng, address)
- [ ] Add `travelDistance` field (Number, optional)
- [ ] Add `additionalCharges` field (Number, optional)
- [ ] Add `scheduledTime` field (Date, optional)
- [ ] Implement distance calculation API
- [ ] Implement pricing calculator for travel charges
- [ ] Update booking creation API to handle home service data
- [ ] Update booking list API to return all fields
- [ ] Add filter query param `?isHomeService=true/false`

### **User App Tasks**
- [ ] Add "Book at Home" / "Book at Shop" option in booking flow
- [ ] Add address input for home service
- [ ] Add location picker/map for accurate address
- [ ] Show estimated travel charges before booking
- [ ] Send `isHomeService` and location data in booking API

### **Vendor App Tasks** (✅ ALREADY DONE)
- [x] Updated Booking model with home service fields
- [x] Added Home Service badge in booking list
- [x] Added Home Service detail card in booking details
- [x] Added map navigation button
- [x] Display travel distance & charges

---

## 🔍 **EXAMPLE SCENARIOS**

### **Scenario 1: Shop Booking (Default)**
```json
{
  "isHomeService": false,
  "customerName": "Raj Kumar",
  "amount": 500
  // Normal shop booking - customer comes to shop
}
```
**Vendor sees:** Regular booking card without any home service indicator

---

### **Scenario 2: Home Service Booking**
```json
{
  "isHomeService": true,
  "customerName": "Priya Sharma",
  "homeServiceAddress": "Flat 304, Green Park, Andheri",
  "travelDistance": 5.2,
  "additionalCharges": 100,
  "amount": 600
}
```
**Vendor sees:** 
- Green "HOME" badge in list
- Full address prominently displayed
- Travel charges: ₹100 (5.2 km)
- "Open in Maps" button

---

## 💡 **BEST PRACTICES**

### **1. Pricing Strategy**
```
Base Service Price: ₹500
+ Travel Charges (₹20/km): ₹100 (for 5km)
= Total: ₹600
```

### **2. Distance Limits**
Consider setting maximum distance:
- Within 5km: Standard charges
- 5-10km: Higher charges
- Above 10km: Not available or premium charges

### **3. UI Indicators**
- **Green color** = Home Service
- **Red/Orange color** = Shop Service
- Clear badges for quick identification

### **4. Backend Validation**
```javascript
// Validate home service bookings
if (booking.isHomeService) {
  if (!booking.homeServiceAddress) {
    throw new Error("Address required for home service");
  }
  if (!booking.customerLocation) {
    throw new Error("Location coordinates required");
  }
}
```

---

## 🚀 **DEPLOYMENT NOTES**

### **Database Migration**
Add new fields to existing bookings table:
```sql
ALTER TABLE bookings ADD COLUMN is_home_service BOOLEAN DEFAULT FALSE;
ALTER TABLE bookings ADD COLUMN home_service_address TEXT;
ALTER TABLE bookings ADD COLUMN customer_lat DECIMAL(10, 8);
ALTER TABLE bookings ADD COLUMN customer_lng DECIMAL(11, 8);
ALTER TABLE bookings ADD COLUMN travel_distance DECIMAL(5, 2);
ALTER TABLE bookings ADD COLUMN additional_charges DECIMAL(10, 2);
ALTER TABLE bookings ADD COLUMN scheduled_time TIMESTAMP;
```

### **Backward Compatibility**
- Existing bookings: `isHomeService = false` by default
- App handles both types seamlessly
- No breaking changes

---

## 📞 **API EXAMPLES**

### **Create Home Service Booking**
```http
POST /api/bookings
Content-Type: application/json

{
  "customerId": "user123",
  "salonId": "salon456",
  "serviceIds": ["service1"],
  "date": "2024-12-15",
  "timeSlot": "10:00 AM",
  "isHomeService": true,
  "homeServiceAddress": "123, ABC Colony, Mumbai",
  "customerLocation": {
    "lat": 19.0760,
    "lng": 72.8777
  }
}
```

### **Get Vendor Bookings**
```http
GET /api/bookings?salonId=salon456
```

### **Filter Home Service Only**
```http
GET /api/bookings?salonId=salon456&isHomeService=true
```

---

## ✅ **TESTING CHECKLIST**

- [ ] Create shop booking - verify works normally
- [ ] Create home service booking - verify all fields saved
- [ ] Vendor app shows home service badge
- [ ] Vendor can see customer address
- [ ] Map button opens correct location
- [ ] Travel charges display correctly
- [ ] Filter by home service works
- [ ] Accept/Reject flow works for both types

---

## 🎉 **SUMMARY**

**Key Points:**
1. ✅ **Single API** - Same booking endpoint with additional fields
2. ✅ **Simple Implementation** - Just add fields to existing model
3. ✅ **Clear Distinction** - `isHomeService` boolean flag
4. ✅ **User Experience** - Vendor sees clear indicators
5. ✅ **Vendor Control** - Can enable/disable anytime

**Benefits:**
- No separate API needed
- Easy to maintain
- Scalable architecture
- Clear booking identification
- Better user experience

---

**🚀 Ready to implement! Share this with your backend team.**

**Questions?** Check code comments in:
- `lib/src/features/bookings/bookings_api.dart`
- `lib/src/features/bookings/booking_details_screen.dart`
- `lib/src/features/bookings/bookings_screen.dart`
