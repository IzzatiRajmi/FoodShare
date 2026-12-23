import 'package:cloud_firestore/cloud_firestore.dart';

class AdminService{
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> _closePendingReport( //method insode class, private cause start with _
    WriteBatch batch,
    String postId,
    String newStatus,
  )async{
    final pending = await _db
    .collection('reports')
    .where('postId',isEqualTo: postId) //keep only reports to this post
    .where('status', isEqualTo: 'pending')
    .get(); //run the query and return the result

    for (final doc in pending.docs){
      batch.update(doc.reference,{
        'status': newStatus, //change the report status
        'revieweAt': FieldValue.serverTimestamp(), //use the server clock for time
      });
    }
  }
//public method so other file can call it
Future<String?> removePost(String postId) async{
  try{ 
    final batch = _db.batch();
    await _closePendingReport(batch, postId, 'removed');
    batch.delete(_db.collection('posts').doc(postId));
    await batch.commit();
    return null;
  } catch (e){
    // this for if something aboved is failed 'e' is error object
    return 'Could not remove the post.Please try again';
  }
}

//same pattern fou user to show hiden posts to user again
Future<String?> restorePost (String postId) async {
  try{
    final batch = _db.batch(); //new empty bundle
    await _closePendingReport(batch, postId, 'dismissed');
    //add an update to the posts itself
    batch.update(_db.collection('posts').doc(postId),{
      'isHidden': false, //visible to users again
      'reportCount': 0, 
    });
    await batch.commit(); //send everthing together
    return null;
  }catch (e){
    return 'Could not restore the posts. Please try again';
  }
}

Future<String?> closeReports (String postId, String newStatus) async{
  try{
    final batch = _db.batch();
    await _closePendingReport(batch, postId, newStatus);
    await batch.commit();
    return null;
  }catch(e){
    return 'Could not update the reports. Please try again.';
  }
}
}