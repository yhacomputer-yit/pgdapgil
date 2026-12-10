part of '../app.dart';

class PrototypeApp extends StatefulWidget {
  const PrototypeApp({super.key});

  @override
  State<PrototypeApp> createState() => _PrototypeAppState();
}

class _PrototypeAppState extends State<PrototypeApp> {
  final _nameController = TextEditingController(text: 'STU-001');
  final _passwordController = TextEditingController(text: '123456');
  final _broadcastController = TextEditingController();
  final _replyController = TextEditingController();

  List<MockStudent> _students = [];
  List<MockMessage> _messages = [];
  List<MockIncome> _incomes = [];
  List<MockExpense> _expenses = [];
  List<MockMonthlyStatement> _monthlyStatements = [];

  PortalRole _role = PortalRole.student;
  MockStudent? _currentStudent;
  int _selectedTab = 0;
  int _selectedReportMonth = 0;
  int _selectedReportYear = 2026;
  int _studentReportMonth = 12;
  int _studentReportYear = 2026;
  bool _isSignedIn = false;
  bool _isLoading = false;
  final _selectedStudentIds = <int>{1, 2, 3};

  List<MockGroup> _groups = [];

  final _studentNameController = TextEditingController();
  final _studentRollNoController = TextEditingController();
  final _studentBalanceController = TextEditingController();
  final _studentPaidController = TextEditingController();
  final _groupNameController = TextEditingController();
  int? _editingStudentId;
  int? _editingGroupId;
  final Set<int> _editingGroupMemberIds = {};

  @override
  void dispose() {
    _nameController.dispose();
    _passwordController.dispose();
    _broadcastController.dispose();
    _replyController.dispose();
    _studentNameController.dispose();
    _studentRollNoController.dispose();
    _studentBalanceController.dispose();
    _studentPaidController.dispose();
    _groupNameController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final username = _nameController.text.trim();
    final password = _passwordController.text;
    if (username.isEmpty || password.isEmpty) {
      _showSnackBar('Enter your account and password.');
      return;
    }
    setState(() => _isLoading = true);
    try {
      // Mock authentication
      await Future.delayed(const Duration(milliseconds: 500));
      
      final isAdmin = username == 'admin';
      final student = isAdmin ? null : MockData.createStudents().firstWhere(
        (s) => s.rollNo == username,
        orElse: () => MockData.createStudents().first,
      );

      setState(() {
        _role = isAdmin ? PortalRole.admin : PortalRole.student;
        _isSignedIn = true;
        _selectedTab = 0;
        _currentStudent = student;
      });

      if (_role == PortalRole.student) {
        await _loadStudentProfile();
      } else {
        await _loadDashboardData();
      }
    } catch (e, stack) {
      print('Login error: $e');
      print(stack);
      _showSnackBar(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _signOut() {
    setState(() {
      _isSignedIn = false;
      _selectedTab = 0;
      _role = PortalRole.student;
      _currentStudent = null;
      _students = [];
      _messages = [];
      _incomes = [];
      _expenses = [];
      _monthlyStatements = [];
      _groups = [];
      _editingStudentId = null;
      _editingGroupId = null;
      _editingGroupMemberIds.clear();
      _replyController.clear();
    });
  }

  Future<void> _loadDashboardData() async {
    try {
      _students = MockData.createStudents();
      _incomes = MockData.createIncomes();
      _expenses = MockData.createExpenses();
      _messages = MockData.createMessages();
      _monthlyStatements = MockData.createMonthlyStatements();
      _groups = MockData.createGroups();

      if (mounted) setState(() {});
    } catch (e, stack) {
      print('Dashboard load error: $e');
      print(stack);
      _showSnackBar('Failed to load data: $e');
    }
  }

  Future<void> _loadStudentProfile() async {
    try {
      final studentId = _currentStudent!.id;
      _messages = MockData.createMessages()
          .where((m) => m.studentIds.contains(studentId))
          .toList();

      if (mounted) setState(() {});
    } catch (e, stack) {
      print('Profile load error: $e');
      print(stack);
      _showSnackBar('Failed to load profile: $e');
    }
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _sendBroadcast() async {
    final message = _broadcastController.text.trim();
    if (message.isEmpty) {
      _showSnackBar('Write a message before sending.');
      return;
    }
    if (_selectedStudentIds.isEmpty) {
      _showSnackBar('Select at least one student.');
      return;
    }
    try {
      final newMessage = MockMessage(
        text: message,
        date: DateTime.now(),
        studentIds: _selectedStudentIds.toSet(),
      );
      setState(() => _messages.add(newMessage));
      _broadcastController.clear();
      _selectedStudentIds.clear();
      _showSnackBar('Message sent to ${_selectedStudentIds.length} student(s).');
    } catch (e) {
      _showSnackBar(e.toString());
    }
  }

  Future<void> _sendStudentResponse() async {
    final student = _currentStudent;
    final response = _replyController.text.trim();
    if (student == null) return;
    if (response.isEmpty) {
      _showSnackBar('Write a response before sending.');
      return;
    }
    try {
      // Find the message this student should respond to
      final matchingMessages = _messages.where((m) => m.studentIds.contains(student.id)).toList();
      if (matchingMessages.isEmpty) {
        _showSnackBar('No message to respond to.');
        return;
      }
      
      // Update student's response
      setState(() {
        final studentIndex = _students.indexWhere((s) => s.id == student.id);
        if (studentIndex >= 0) {
          _students[studentIndex].hasResponded = true;
          _students[studentIndex].response = response;
        }
        if (_currentStudent != null) {
          _currentStudent!.hasResponded = true;
          _currentStudent!.response = response;
        }
      });
      
      _replyController.clear();
      _showSnackBar('Your response has been sent.');
    } catch (e, stack) {
      print('Send response error: $e');
      print(stack);
      _showSnackBar(e.toString());
    }
  }

  Future<void> _createStudent() async {
    final name = _studentNameController.text.trim();
    final rollNo = _studentRollNoController.text.trim();
    final balance = double.tryParse(_studentBalanceController.text.trim()) ?? 0;
    final paid = double.tryParse(_studentPaidController.text.trim()) ?? 0;
    if (name.isEmpty || rollNo.isEmpty) {
      _showSnackBar('Name and roll number are required.');
      return;
    }
    try {
      final newId = _students.isEmpty ? 1 : _students.map((s) => s.id).reduce((a, b) => a > b ? a : b) + 1;
      final newStudent = MockStudent(
        id: newId,
        name: name,
        rollNo: rollNo,
        balance: balance,
        paid: paid,
      );
      setState(() => _students.add(newStudent));
      _clearStudentForm();
      _showSnackBar('Student added.');
    } catch (e) {
      _showSnackBar(e.toString());
    }
  }

  Future<void> _updateStudent(int id) async {
    final name = _studentNameController.text.trim();
    final rollNo = _studentRollNoController.text.trim();
    final balance = double.tryParse(_studentBalanceController.text.trim()) ?? 0;
    final paid = double.tryParse(_studentPaidController.text.trim()) ?? 0;
    if (name.isEmpty || rollNo.isEmpty) {
      _showSnackBar('Name and roll number are required.');
      return;
    }
    try {
      setState(() {
        final index = _students.indexWhere((s) => s.id == id);
        if (index >= 0) {
          _students[index] = MockStudent(
            id: id,
            name: name,
            rollNo: rollNo,
            balance: balance,
            paid: paid,
          )..hasResponded = _students[index].hasResponded
           ..response = _students[index].response;
        }
      });
      _clearStudentForm();
      _showSnackBar('Student updated.');
    } catch (e) {
      _showSnackBar(e.toString());
    }
  }

  Future<void> _deleteStudent(int id) async {
    try {
      setState(() => _students.removeWhere((s) => s.id == id));
      _showSnackBar('Student deleted.');
    } catch (e) {
      _showSnackBar(e.toString());
    }
  }

  void _clearStudentForm() {
    _studentNameController.clear();
    _studentRollNoController.clear();
    _studentBalanceController.clear();
    _studentPaidController.clear();
    setState(() => _editingStudentId = null);
  }

  void _startEditingStudent(MockStudent student) {
    _editingStudentId = student.id;
    _studentNameController.text = student.name;
    _studentRollNoController.text = student.rollNo;
    _studentBalanceController.text = student.balance.toStringAsFixed(2);
    _studentPaidController.text = student.paid.toStringAsFixed(2);
  }

  Future<void> _createGroup() async {
    final name = _groupNameController.text.trim();
    if (name.isEmpty) {
      _showSnackBar('Group name is required.');
      return;
    }
    try {
      final newId = _groups.isEmpty ? 1 : _groups.map((g) => g.id).reduce((a, b) => a > b ? a : b) + 1;
      final newGroup = MockGroup(
        id: newId,
        name: name,
        memberCount: _editingGroupMemberIds.length,
        createdAt: DateTime.now(),
        memberIds: _editingGroupMemberIds.toList(),
      );
      setState(() {
        _groups.add(newGroup);
        _groupNameController.clear();
        _editingGroupMemberIds.clear();
      });
      _showSnackBar('Group added.');
    } catch (e) {
      _showSnackBar(e.toString());
    }
  }

  Future<void> _updateGroup(int id) async {
    final name = _groupNameController.text.trim();
    if (name.isEmpty) {
      _showSnackBar('Group name is required.');
      return;
    }
    try {
      setState(() {
        final index = _groups.indexWhere((g) => g.id == id);
        if (index >= 0) {
          _groups[index] = MockGroup(
            id: id,
            name: name,
            memberCount: _editingGroupMemberIds.length,
            createdAt: _groups[index].createdAt,
            memberIds: _editingGroupMemberIds.toList(),
          );
        }
        _groupNameController.clear();
        _editingGroupMemberIds.clear();
        _editingGroupId = null;
      });
      _showSnackBar('Group updated.');
    } catch (e) {
      _showSnackBar(e.toString());
    }
  }

  Future<void> _deleteGroup(int id) async {
    try {
      setState(() => _groups.removeWhere((g) => g.id == id));
      _showSnackBar('Group deleted.');
    } catch (e) {
      _showSnackBar(e.toString());
    }
  }

  void _startEditingGroup(MockGroup group) {
    setState(() {
      _editingGroupId = group.id;
    });
    _groupNameController.text = group.name;
    _editingGroupMemberIds.clear();
    _editingGroupMemberIds.addAll(group.memberIds);
  }

  void _clearGroupForm() {
    setState(() {
      _editingGroupId = null;
    });
    _groupNameController.clear();
    _editingGroupMemberIds.clear();
  }

  Future<void> _setGroupMembers(int groupId) async {
    try {
      setState(() {
        final index = _groups.indexWhere((g) => g.id == groupId);
        if (index >= 0) {
          _groups[index] = MockGroup(
            id: _groups[index].id,
            name: _groups[index].name,
            memberCount: _editingGroupMemberIds.length,
            createdAt: _groups[index].createdAt,
            memberIds: _editingGroupMemberIds.toList(),
          );
        }
        _clearGroupForm();
      });
      _showSnackBar('Group members updated.');
    } catch (e) {
      _showSnackBar(e.toString());
    }
  }

  Future<void> _addIncome(MockIncome income) async {
    try {
      setState(() => _incomes.add(income));
    } catch (e) {
      _showSnackBar(e.toString());
    }
  }

  Future<void> _addExpense(MockExpense expense, {XFile? voucherFile}) async {
    try {
      setState(() => _expenses.add(expense));
    } catch (e) {
      _showSnackBar(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isSignedIn) {
      return _LoginScreen(
        nameController: _nameController,
        passwordController: _passwordController,
        onSignIn: _signIn,
        isLoading: _isLoading,
      );
    }

    final isAdmin = _role == PortalRole.admin;
    final student = _currentStudent;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(
              roleLabel: isAdmin ? 'ADMIN PORTAL' : 'STUDENT PORTAL',
              onSignOut: _signOut,
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                      : _selectedTab == 0
                          ? isAdmin
                              ? _AdminOverview(
                                  students: _students,
                                  messages: _messages,
                                )
                              : student == null
                                  ? const Center(child: CircularProgressIndicator())
                                  : _StudentOverview(
                                  student: student,
                                  incomes: _incomes
                                      .where((i) => i.studentId == student.id)
                                      .toList(),
                                )
                      : isAdmin
                      ? _selectedTab == 1
                          ? _StudentDirectory(
                              students: _students,
                              onCreate: _createStudent,
                              onUpdate: (id) => _updateStudent(id),
                              onDelete: (id) => _deleteStudent(id),
                              editingStudentId: _editingStudentId,
                              nameController: _studentNameController,
                              rollNoController: _studentRollNoController,
                              balanceController: _studentBalanceController,
                              paidController: _studentPaidController,
                              onStartEditing: _startEditingStudent,
                              onClearForm: _clearStudentForm,
                            )
                          : _selectedTab == 2
                          ? _GroupsPage(
                              groups: _groups,
                              students: _students,
                              editingGroupId: _editingGroupId,
                              groupNameController: _groupNameController,
                              editingGroupMemberIds: _editingGroupMemberIds,
                              onCreateGroup: _createGroup,
                              onUpdateGroup: (id) => _updateGroup(id),
                              onDeleteGroup: (id) => _deleteGroup(id),
                              onSetGroupMembers: (id) => _setGroupMembers(id),
                              onStartEditingGroup: _startEditingGroup,
                              onClearGroupForm: _clearGroupForm,
                              onToggleMember: (id) {
                                setState(() {
                                  if (_editingGroupMemberIds.contains(id)) {
                                    _editingGroupMemberIds.remove(id);
                                  } else {
                                    _editingGroupMemberIds.add(id);
                                  }
                                });
                              },
                            )
                          : _selectedTab == 3
                          ? _AdminReportsPage(
                              statements: _monthlyStatements,
                              selectedMonth: _selectedReportMonth,
                              selectedYear: _selectedReportYear,
                              onMonthChanged: (month) {
                                setState(() => _selectedReportMonth = month);
                              },
                              onYearChanged: (year) {
                                setState(() => _selectedReportYear = year);
                              },
                            )
                          : _selectedTab == 4
                          ? _AdminEntryPage(
                              students: _students,
                              incomes: _incomes,
                              expenses: _expenses,
                              onAddIncome: _addIncome,
                              onAddExpense: _addExpense,
                            )
                          : _BroadcastPage(
                              students: _students,
                              selectedStudentIds: _selectedStudentIds,
                              controller: _broadcastController,
                              onSelectionChanged: (id, selected) {
                                setState(() {
                                  if (selected) {
                                    _selectedStudentIds.add(id);
                                  } else {
                                    _selectedStudentIds.remove(id);
                                  }
                                });
                              },
                              onSelectAll: (selected) {
                                setState(() {
                                  if (selected) {
                                    _selectedStudentIds.addAll(
                                      _students.map((student) => student.id),
                                    );
                                  } else {
                                    _selectedStudentIds.clear();
                                  }
                                });
                              },
                              onSend: _sendBroadcast,
                            )
                       : _selectedTab == 1
                       ? student == null
                           ? const Center(child: CircularProgressIndicator())
                           : _StudentMessages(
                               student: student,
                               messages: _messages,
                               controller: _replyController,
                               onSend: _sendStudentResponse,
                             )
                       : _selectedTab == 2
                       ? student == null
                           ? const Center(child: CircularProgressIndicator())
                           : _StudentClassmates(
                               students: _students,
                               currentStudent: student,
                             )
                       : _selectedTab == 3
                       ? student == null
                           ? const Center(child: CircularProgressIndicator())
                           : _StudentReportsPage(
                               students: _students,
                               incomes: _incomes,
                               selectedMonth: _studentReportMonth,
                               selectedYear: _studentReportYear,
                               onMonthChanged: (month) {
                                 setState(() => _studentReportMonth = month);
                               },
                               onYearChanged: (year) {
                                 setState(() => _studentReportYear = year);
                               },
                             )
                       : _StudentReportsPage(
                           students: _students,
                           incomes: _incomes,
                           selectedMonth: _studentReportMonth,
                           selectedYear: _studentReportYear,
                           onMonthChanged: (month) {
                             setState(() => _studentReportMonth = month);
                           },
                           onYearChanged: (year) {
                             setState(() => _studentReportYear = year);
                           },
                         ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _FloatingBottomNav(
        isAdmin: isAdmin,
        selectedIndex: _selectedTab,
        onSelect: (index) => setState(() => _selectedTab = index),
      ),
    );
  }
}
