import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/expense_model.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ExpenseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> addExpense(ExpenseModel expense) async {
    final uid = _auth.currentUser!.uid;

    await _firestore
        .collection("users")
        .doc(uid)
        .collection("expenses")
        .add(expense.toMap());
  }

  Future<List<ExpenseModel>> getExpenses() async {
    try {
      final uid = _auth.currentUser!.uid;

      final snapshot = await _firestore
          .collection("users")
          .doc(uid)
          .collection("expenses")
          .get();

      return snapshot.docs.map((doc) {
        return ExpenseModel.fromMap(doc.data(), doc.id);
      }).toList();

      
    } catch (e) {
      throw Exception(e);
    }
  }



Future<void> deleteExpense(String expenseId) async {

try{
  final uid = _auth.currentUser!.uid;
await _firestore.collection("users").doc(uid).collection("expenses").doc(expenseId).delete();
} on FirebaseAuthException catch (e){
  throw Exception(e.toString());
}



}

Future<void> updateExpense(ExpenseModel expense)async{
 try{
  
 final uid = _auth.currentUser!.uid; 


await _firestore.collection("users").doc(uid).collection("expenses").doc(expense.id).update(expense.toMap());
 } catch (e){
  throw Exception(e.toString());
 }

}



}
