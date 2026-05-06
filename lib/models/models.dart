import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// ── User Model ───────────────────────────────────────────────
class UserModel {
  final String uid;
  final String name;
  final String email;
  final String role; // admin | official | resident
  final String purok;
  final String status; // Active | Suspended
  final String avatarInitials;
  final DateTime createdAt;
  final String contactNum;
  final String address;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.purok = '',
    this.status = 'Active',
    this.avatarInitials = '',
    required this.createdAt,
    this.contactNum = '',
    this.address = '',
  });

  factory UserModel.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      name: d['name'] ?? '',
      email: d['email'] ?? '',
      role: d['role'] ?? 'resident',
      purok: d['purok'] ?? '',
      status: d['status'] ?? 'Active',
      avatarInitials: d['avatarInitials'] ?? (d['name'] as String? ?? '?')[0].toUpperCase(),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      contactNum: d['contactNum'] ?? '',
      address: d['address'] ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'email': email,
    'role': role,
    'purok': purok,
    'status': status,
    'avatarInitials': avatarInitials.isEmpty ? name[0].toUpperCase() : avatarInitials,
    'createdAt': FieldValue.serverTimestamp(),
    'contactNum': contactNum,
    'address': address,
  };
}

// ── Document Request Model ───────────────────────────────────
class RequestModel {
  final String id;
  final String refNum;
  final String residentId;
  final String residentName;
  final String docType;
  final String purpose;
  final DateTime filedAt;
  final String status; // Pending | Processing | Ready | Released | Rejected
  final String remarks;

  RequestModel({
    required this.id,
    required this.refNum,
    required this.residentId,
    required this.residentName,
    required this.docType,
    required this.purpose,
    required this.filedAt,
    required this.status,
    this.remarks = '',
  });

  factory RequestModel.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return RequestModel(
      id: doc.id,
      refNum: d['refNum'] ?? doc.id.substring(0, 7).toUpperCase(),
      residentId: d['residentId'] ?? '',
      residentName: d['residentName'] ?? '',
      docType: d['docType'] ?? '',
      purpose: d['purpose'] ?? '',
      filedAt: (d['filedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: d['status'] ?? 'Pending',
      remarks: d['remarks'] ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
    'refNum': refNum,
    'residentId': residentId,
    'residentName': residentName,
    'docType': docType,
    'purpose': purpose,
    'filedAt': FieldValue.serverTimestamp(),
    'status': status,
    'remarks': remarks,
    'updatedAt': FieldValue.serverTimestamp(),
  };
}

// ── Announcement Model ───────────────────────────────────────
class AnnouncementModel {
  final String id;
  final String title;
  final String category; // General | Emergency | Event | Health | Regulatory
  final String message;
  final String audience;
  final DateTime postedAt;
  final String postedBy;

  AnnouncementModel({
    required this.id,
    required this.title,
    required this.category,
    required this.message,
    required this.audience,
    required this.postedAt,
    required this.postedBy,
  });

  factory AnnouncementModel.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return AnnouncementModel(
      id: doc.id,
      title: d['title'] ?? '',
      category: d['category'] ?? 'General',
      message: d['message'] ?? '',
      audience: d['audience'] ?? 'All Residents',
      postedAt: (d['postedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      postedBy: d['postedBy'] ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
    'title': title,
    'category': category,
    'message': message,
    'audience': audience,
    'postedAt': FieldValue.serverTimestamp(),
    'postedBy': postedBy,
  };

  Color get dotColor {
    switch (category) {
      case 'Emergency':  return const Color(0xFFDC2626);
      case 'Event':      return const Color(0xFF0E7490);
      case 'Health':     return const Color(0xFF059669);
      case 'Regulatory': return const Color(0xFFD97706);
      default:           return const Color(0xFF0284C7);
    }
  }
}

// ── Blotter Model ────────────────────────────────────────────
class BlotterModel {
  final String id;
  final String complainant;
  final String incidentType;
  final String location;
  final String description;
  final String status; // Pending | Under Review | Resolved
  final DateTime filedAt;

  BlotterModel({
    required this.id,
    required this.complainant,
    required this.incidentType,
    required this.location,
    required this.description,
    required this.status,
    required this.filedAt,
  });

  factory BlotterModel.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return BlotterModel(
      id: doc.id,
      complainant: d['complainant'] ?? '',
      incidentType: d['incidentType'] ?? '',
      location: d['location'] ?? '',
      description: d['description'] ?? '',
      status: d['status'] ?? 'Pending',
      filedAt: (d['filedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'complainant': complainant,
    'incidentType': incidentType,
    'location': location,
    'description': description,
    'status': status,
    'filedAt': FieldValue.serverTimestamp(),
  };
}

// ── Public Disclosure Model ──────────────────────────────────
class DisclosureModel {
  final String id;
  final String title;
  final String category;
  final String fileUrl;
  final String fileSizeLabel;
  final DateTime uploadedAt;
  final int downloadCount;

  DisclosureModel({
    required this.id,
    required this.title,
    required this.category,
    required this.fileUrl,
    required this.fileSizeLabel,
    required this.uploadedAt,
    this.downloadCount = 0,
  });

  factory DisclosureModel.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return DisclosureModel(
      id: doc.id,
      title: d['title'] ?? '',
      category: d['category'] ?? '',
      fileUrl: d['fileUrl'] ?? '',
      fileSizeLabel: d['fileSizeLabel'] ?? '',
      uploadedAt: (d['uploadedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      downloadCount: d['downloadCount'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
    'title': title,
    'category': category,
    'fileUrl': fileUrl,
    'fileSizeLabel': fileSizeLabel,
    'uploadedAt': FieldValue.serverTimestamp(),
    'downloadCount': downloadCount,
  };
}

// ── Audit Log Model ──────────────────────────────────────────
class AuditLogModel {
  final String id;
  final String action;
  final String performedBy;
  final String performedByRole;
  final String targetId;
  final String module;
  final DateTime timestamp;

  AuditLogModel({
    required this.id,
    required this.action,
    required this.performedBy,
    required this.performedByRole,
    this.targetId = '',
    required this.module,
    required this.timestamp,
  });

  factory AuditLogModel.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return AuditLogModel(
      id: doc.id,
      action: d['action'] ?? '',
      performedBy: d['performedBy'] ?? '',
      performedByRole: d['performedByRole'] ?? '',
      targetId: d['targetId'] ?? '',
      module: d['module'] ?? '',
      timestamp: (d['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
