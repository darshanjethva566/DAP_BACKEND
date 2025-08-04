import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:das_app/app/data/models/appointment_model.dart';

class AppointmentsRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final CollectionReference _appointmentsCollection = 
      FirebaseFirestore.instance.collection('appointments');
  
  // Get appointments for a user (customer)
  Future<List<AppointmentModel>> getAppointmentsByUser(String userId) async {
    try {
      final QuerySnapshot snapshot = await _appointmentsCollection
          .where('userId', isEqualTo: userId)
          .orderBy('date', descending: true)
          .get();
          
      return snapshot.docs
          .map((doc) => AppointmentModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error getting user appointments: $e');
      return [];
    }
  }
  
  // Get appointments for a provider (business)
  Future<List<AppointmentModel>> getAppointmentsByProvider(String providerId) async {
    try {
      final QuerySnapshot snapshot = await _appointmentsCollection
          .where('providerId', isEqualTo: providerId)
          .orderBy('date', descending: true)
          .get();
          
      return snapshot.docs
          .map((doc) => AppointmentModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error getting provider appointments: $e');
      return [];
    }
  }
  
  // Create a new appointment
  Future<AppointmentModel?> createAppointment(AppointmentModel appointment) async {
    try {
      final docRef = _appointmentsCollection.doc();
      
      final newAppointment = AppointmentModel(
        id: docRef.id,
        userId: appointment.userId,
        providerId: appointment.providerId,
        userName: appointment.userName,
        userPhone: appointment.userPhone,
        providerName: appointment.providerName,
        serviceName: appointment.serviceName,
        date: appointment.date,
        duration: appointment.duration,
        price: appointment.price,
        status: AppointmentStatus.pending, // Always start as pending
        notes: appointment.notes,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      await docRef.set(newAppointment.toMap());
      return newAppointment;
    } catch (e) {
      print('Error creating appointment: $e');
      return null;
    }
  }
  
  // Update appointment status
  Future<void> updateAppointmentStatus(String appointmentId, AppointmentStatus status) async {
    try {
      await _appointmentsCollection.doc(appointmentId).update({
        'status': status.toString().split('.').last,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating appointment status: $e');
      throw e;
    }
  }
  
  // Delete an appointment
  Future<void> deleteAppointment(String appointmentId) async {
    try {
      await _appointmentsCollection.doc(appointmentId).delete();
    } catch (e) {
      print('Error deleting appointment: $e');
      throw e;
    }
  }
  
  // Update appointment details
  Future<AppointmentModel?> updateAppointment(AppointmentModel appointment) async {
    try {
      final updatedAppointment = appointment.copyWith(
        updatedAt: DateTime.now(),
      );
      
      await _appointmentsCollection
          .doc(appointment.id)
          .update(updatedAppointment.toMap());
          
      return updatedAppointment;
    } catch (e) {
      print('Error updating appointment: $e');
      return null;
    }
  }
  
  // Get a single appointment by ID
  Future<AppointmentModel?> getAppointmentById(String appointmentId) async {
    try {
      final DocumentSnapshot doc = await _appointmentsCollection.doc(appointmentId).get();
      
      if (doc.exists) {
        return AppointmentModel.fromMap(doc.data() as Map<String, dynamic>);
      } else {
        return null;
      }
    } catch (e) {
      print('Error getting appointment by ID: $e');
      return null;
    }
  }
  
  // Get appointments by date range
  Future<List<AppointmentModel>> getAppointmentsByDateRange(
    String providerId, 
    DateTime startDate, 
    DateTime endDate
  ) async {
    try {
      final QuerySnapshot snapshot = await _appointmentsCollection
          .where('providerId', isEqualTo: providerId)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .orderBy('date', descending: false)
          .get();
          
      return snapshot.docs
          .map((doc) => AppointmentModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error getting appointments by date range: $e');
      return [];
    }
  }
} 