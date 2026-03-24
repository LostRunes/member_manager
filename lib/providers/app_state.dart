import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/member.dart';
import '../models/project.dart';
import '../models/meeting.dart';
import '../models/domain_stats.dart';
import '../models/profile.dart';

class AppState extends ChangeNotifier {
  final supabase = Supabase.instance.client;

  List<Member> _members = [];
  List<Project> _projects = [];
  List<Meeting> _meetings = [];
  List<DomainStats> _domainStats = [];
  Profile? _currentProfile;
  // Store attendance as: meetingId -> { memberId: isPresent }
  Map<String, Map<String, bool>> _attendanceData = {};
  
  String _searchQuery = '';
  String _selectedDomain = 'All Domains';
  String _selectedStatus = 'Status';
  String _selectedProjectStatusFilter = 'All';
  bool _isLoading = false;
  int _selectedTabIndex = 0;

  // Attendance-specific state
  String _attendanceDomainFilter = 'All Domains';
  String _attendanceSortBy = 'Name (A-Z)';

  AppState() {
    _initializeData();
    _setupAuthListener();
    _setupRealtimeListeners();
  }

  // Getters
  List<Member> get members => _members;
  List<Project> get projects => _projects;
  List<Meeting> get meetings => _meetings;
  List<DomainStats> get domainStats => _domainStats;
  Profile? get currentProfile => _currentProfile;
  bool get isLoading => _isLoading;
  
  String get searchQuery => _searchQuery;
  String get selectedDomain => _selectedDomain;
  String get selectedStatus => _selectedStatus;

  String get selectedProjectStatusFilter => _selectedProjectStatusFilter;

  Session? get currentSession => supabase.auth.currentSession;
  bool get isLoggedIn => currentSession != null;

  int get selectedTabIndex => _selectedTabIndex;
  
  void setTabIndex(int index) {
    _selectedTabIndex = index;
    notifyListeners();
  }

  String get attendanceDomainFilter => _attendanceDomainFilter;
  String get attendanceSortBy => _attendanceSortBy;

  void setAttendanceDomainFilter(String domain) {
    _attendanceDomainFilter = domain;
    notifyListeners();
  }

  void setAttendanceSortBy(String sortBy) {
    _attendanceSortBy = sortBy;
    notifyListeners();
  }

  // Filtered lists
  List<Member> get filteredMembers {
    return _members.where((member) {
      final matchesSearch = member.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          member.email.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          member.domain.toLowerCase().contains(_searchQuery.toLowerCase());
      
      final matchesDomain = _selectedDomain == 'All Domains' || member.domain == _selectedDomain;
      
      return matchesSearch && matchesDomain;
    }).toList();
  }
  // Filtered lists for Attendance page
  List<Member> get attendanceFilteredMembers {
    List<Member> filtered = _members.where((member) {
      final matchesDomain = _attendanceDomainFilter == 'All Domains' || member.domain == _attendanceDomainFilter;
      return matchesDomain;
    }).toList();

    // Sorting
    if (_attendanceSortBy == 'Name (A-Z)') {
      filtered.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    } else if (_attendanceSortBy == 'Name (Z-A)') {
      filtered.sort((a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()));
    } else if (_attendanceSortBy == 'Role') {
      filtered.sort((a, b) => a.roleString.compareTo(b.roleString));
    }

    return filtered;
  }

  // Initialization
  Future<void> _initializeData() async {
    if (_isLoading || !isLoggedIn) return;
    _setLoading(true);
    try {
      print('Starting robust data initialization for user: ${supabase.auth.currentUser?.email}');
      // Sequential fetching to avoid overwhelming connection pool during handshake
      await _retryFetch(fetchMembers, 'Members');
      await _retryFetch(fetchProjects, 'Projects');
      await _retryFetch(fetchMeetings, 'Meetings');
      await _retryFetch(fetchDomainStats, 'Domain Stats');
      await _retryFetch(fetchAllAttendance, 'Attendance');
      await _retryFetch(fetchCurrentProfile, 'Current Profile');
      print('Robust initialization complete.');
    } catch (e) {
      print('Warning: Final initialization state may be incomplete: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _retryFetch(Future<void> Function() fetchFn, String name, {int maxRetries = 3}) async {
    int attempt = 0;
    while (attempt < maxRetries) {
      try {
        await fetchFn();
        return; // Success
      } catch (e) {
        attempt++;
        print('Attempt $attempt failed for $name: $e');
        if (attempt >= maxRetries) rethrow;
        // Exponential backoff with jitter
        final delay = Duration(milliseconds: 500 * attempt + (DateTime.now().millisecond % 500));
        await Future.delayed(delay);
      }
    }
  }

  void _setupAuthListener() {
    supabase.auth.onAuthStateChange.listen((data) {
      final event = data.event;
      if (event == AuthChangeEvent.signedIn || event == AuthChangeEvent.tokenRefreshed) {
        _initializeData();
      }
      notifyListeners();
    });
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // Fetching Data
  Future<void> fetchMembers() async {
    print('Fetching members from Supabase...');
    final data = await supabase.from('members').select().order('name');
    print('Fetched ${data.length} members.');
    _members = (data as List).map((e) => Member.fromJson(e)).toList();
    notifyListeners();
  }

  Future<void> fetchProjects() async {
    final data = await supabase.from('projects').select();
    _projects = (data as List).map((e) => Project.fromJson(e)).toList();
    notifyListeners();
  }

  Future<void> fetchMeetings() async {
    final data = await supabase.from('meetings').select();
    _meetings = (data as List).map((e) => Meeting.fromJson(e)).toList();
    _meetings.sort((a, b) => b.dateTime.compareTo(a.dateTime));
    notifyListeners();
  }

  Future<void> fetchDomainStats() async {
    final response = await supabase.from('domain_analytics').select();
    final projectsResponse = await supabase.from('domain_projects').select();

    final List<DomainStats> stats = [];
    for (var d in response) {
      final p = projectsResponse.firstWhere((element) => element['domain'] == d['domain'], orElse: () => {'active_projects': 0});
      stats.add(DomainStats.fromJson({
        ...d,
        'active_projects': p['active_projects'],
      }));
    }
    
    _domainStats = stats;
    notifyListeners();
  }

  void _setupRealtimeListeners() {
    // Listen to Meetings
    supabase
        .channel('public:meetings_changes')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'meetings',
          callback: (payload) {
            fetchMeetings();
          },
        )
        .subscribe();

    // Listen to Attendance
    supabase
        .channel('public:attendance_changes')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'meeting_attendance',
          callback: (payload) {
            print('Realtime architecture update');
            fetchAllAttendance();
          },
        )
        .subscribe();
  }

  Map<String, bool> getAttendanceForMeeting(String meetingId) {
    return _attendanceData[meetingId] ?? {};
  }

  Future<void> fetchAllAttendance() async {
    final data = await supabase.from('meeting_attendance').select();
    
    final Map<String, Map<String, bool>> newAttendance = {};
    for (var row in data) {
      final meetingId = row['meeting_id'].toString();
      final memberId = row['member_id'].toString();
      final present = row['present'] as bool;
      
      if (!newAttendance.containsKey(meetingId)) {
        newAttendance[meetingId] = {};
      }
      newAttendance[meetingId]![memberId] = present;
    }
    
    _attendanceData = newAttendance;
    notifyListeners();
  }

  Future<void> fetchMeetingAttendance(String meetingId) async {
    try {
      final data = await supabase
          .from('meeting_attendance')
          .select()
          .eq('meeting_id', meetingId);

      Map<String, bool> attendanceMap = {};
      for (var row in data) {
        attendanceMap[row['member_id'].toString()] = row['present'] as bool;
      }

      _attendanceData[meetingId] = attendanceMap;
      notifyListeners();
    } catch (e) {
      print('Error fetching attendance for meeting $meetingId: $e');
    }
  }

  Future<void> fetchCurrentProfile() async {
    final user = supabase.auth.currentUser;
    if (user == null) {
      _currentProfile = null;
      notifyListeners();
      return;
    }

    try {
      final data = await supabase
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (data == null) {
        // Create initial profile if missing
        final newProfile = {
          'id': user.id,
          'full_name': user.userMetadata?['full_name'] ?? 'New Member',
          'email': user.email,
          'domain': 'Management',
          'role': 'researcher',
          'rank': 'Administrator',
        };
        await supabase.from('profiles').insert(newProfile);
        _currentProfile = Profile.fromJson(newProfile);
      } else {
        _currentProfile = Profile.fromJson(data);
      }
      notifyListeners();
    } catch (e) {
      print('Error fetching profile: $e');
    }
  }

  Future<void> updateProfile(Map<String, dynamic> updates) async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      await supabase.from('profiles').update(updates).eq('id', user.id);
      await fetchCurrentProfile();
    } catch (e) {
      print('Error updating profile: $e');
      rethrow;
    }
  }

  // Actions
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedDomain(String domain) {
    _selectedDomain = domain;
    notifyListeners();
  }

  void setSelectedStatus(String status) {
    _selectedStatus = status;
    notifyListeners();
  }

  void setProjectStatusFilter(String filter) {
    _selectedProjectStatusFilter = filter;
    notifyListeners();
  }

  Future<void> addMeeting(Meeting meeting) async {
    try {
      final data = meeting.toJson();
      
      // If ID is numeric (from millisecondsSinceEpoch) or doesn't look like a UUID,
      // remove it so Supabase can generate a valid UUID.
      if (!meeting.id.contains('-')) {
        data.remove('id');
      }
      
      await supabase.from('meetings').insert(data);
      await fetchMeetings();
    } catch (e) {
      print('Error adding meeting: $e');
      rethrow; // Rethrow to allow UI to handle error if needed
    }
  }

  Future<void> deleteMember(String id) async {
    try {
      await supabase.from('members').delete().match({'id': id});
      await fetchMembers();
    } catch (e) {
      print('Error deleting member: $e');
    }
  }

  Future<void> addMember(Member member) async {
    try {
      final data = member.toJson();
      
      // If the ID is a placeholder (doesn't contain a hyphen which a UUID would),
      // we remove it so Supabase can generate a proper UUID.
      if (!member.id.contains('-')) {
        data.remove('id');
        await supabase.from('members').insert(data);
      } else {
        await supabase.from('members').upsert(data);
      }
      
      await fetchMembers();
    } catch (e) {
      print('Error saving member: $e');
    }
  }

  Future<void> toggleMeetingAttendance(String meetingId, String memberId) async {
    if (meetingId.isEmpty || memberId.isEmpty) return;

    try {
      // Optimistic Update
      final currentMap = Map<String, bool>.from(getAttendanceForMeeting(meetingId));
      final isCurrentlyPresent = currentMap[memberId] == true;
      currentMap[memberId] = !isCurrentlyPresent;
      _attendanceData[meetingId] = currentMap;
      notifyListeners();

      final existing = await supabase
          .from('meeting_attendance')
          .select()
          .eq('meeting_id', meetingId)
          .eq('member_id', memberId)
          .maybeSingle();

      if (existing == null) {
        await supabase.from('meeting_attendance').insert({
          'meeting_id': meetingId,
          'member_id': memberId,
          'present': true
        });
      } else {
        await supabase.from('meeting_attendance').update({
          'present': !(existing['present'] as bool)
        }).eq('id', existing['id']);
      }
      
      // We don't need to call fetchMeetingAttendance here because the realtime listener will handle it,
      // and we already did an optimistic update.
    } catch (e) {
      print('Error toggling attendance for meeting $meetingId: $e');
      await fetchMeetingAttendance(meetingId);
    }
  }

  Future<void> markAllAttendance(String meetingId, List<String> memberIds, bool present) async {
    if (meetingId.isEmpty || memberIds.isEmpty) return;

    try {
      // Optimistic Update
      final currentMap = Map<String, bool>.from(getAttendanceForMeeting(meetingId));
      for (var id in memberIds) {
        currentMap[id] = present;
      }
      _attendanceData[meetingId] = currentMap;
      notifyListeners();

      // Bulk upsert to Supabase
      final List<Map<String, dynamic>> upsertData = memberIds.map((id) => {
        'meeting_id': meetingId,
        'member_id': id,
        'present': present,
      }).toList();

      await supabase.from('meeting_attendance').upsert(
        upsertData,
        onConflict: 'meeting_id,member_id',
      );
      
      // Realtime listener will confirm, but we already updated locally.
    } catch (e) {
      print('Error bulk marking attendance: $e');
      await fetchMeetingAttendance(meetingId);
    }
  }

  Future<void> updateProjectStatus(String projectId, ProjectStatus status) async {
    try {
      await supabase.from('projects').update({
        'status': status.name,
      }).match({'id': projectId});
      
      await fetchProjects();
    } catch (e) {
      print('Error updating project status: $e');
    }
  }

  // Auth
  Future<bool> login(String email, String password) async {
    try {
      final res = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      print("LOGIN SUCCESS: ${res.user?.email}");

      await _initializeData();
      return true;
    } catch (e) {
      print("SUPABASE LOGIN ERROR:");
      print(e.toString());
      return false;
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      await supabase.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: 'io.supabase.flutter://login-callback',
      );
    } catch (e) {
      print("GOOGLE LOGIN ERROR: $e");
      rethrow;
    }
  }

  Future<void> logout() async {
    await supabase.auth.signOut();
    _members = [];
    _projects = [];
    _meetings = [];
    notifyListeners();
  }

  // Dynamic User Info
  String get userName => _currentProfile?.fullName ?? currentSession?.user.userMetadata?['full_name'] ?? 'Alex Rivera';
  String get userEmail => _currentProfile?.email ?? currentSession?.user.email ?? 'club.lead@tech.edu';
  String get userRole => _currentProfile?.rank ?? 'Club Lead'; 

  Future<void> updateDisplayName(String name) async {
    try {
      await updateProfile({'full_name': name});
      await supabase.auth.updateUser(UserAttributes(data: {'full_name': name}));
      notifyListeners();
    } catch (e) {
      print('Error updating display name: $e');
      rethrow;
    }
  }

  // Dashboard Stats & Trends
  int get totalMembers => _members.length;
  int get activeProjects => _projects.where((p) => p.status == ProjectStatus.onTrack).length;
  double get avgAttendance {
    if (_members.isEmpty) return 0.0;
    final total = _members.fold(0, (sum, m) => sum + m.attendance);
    return (total / _members.length).toDouble();
  }

  // Activity Feed (Simplified for now - combining recent members and meetings)
  List<Map<String, dynamic>> get activityFeed {
    final List<Map<String, dynamic>> feed = [];
    
    // Add meeting activities
    for (var meeting in _meetings.take(5)) {
      feed.add({
        'title': 'New Meeting: ${meeting.title}',
        'subtitle': 'Location: ${meeting.location}',
        'type': 'meeting',
        'time': meeting.dateTime,
        'icon': Icons.event,
        'color': Colors.blue,
      });
    }

    // Add member activities
    for (var member in _members.take(5)) {
      feed.add({
        'title': 'Member Update: ${member.name}',
        'subtitle': '${member.domain} - ${member.roleString}',
        'type': 'member',
        'time': DateTime.now(), // Real created_at would be better
        'icon': Icons.person_add,
        'color': member.statusColor,
      });
    }

    feed.sort((a, b) => (b['time'] as DateTime).compareTo(a['time'] as DateTime));
    return feed;
  }
}
