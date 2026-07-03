/**
 * Copyright (c) 2023-2026 JIP Academy (Tokyo, Japan).
 * Developed by JIP Academy R&D Team / Nguyen Minh Phuong.
 * All rights reserved.
 *
 * Unauthorized copying, modification, distribution, or use of this source code,
 * in whole or in part, is strictly prohibited without prior written permission.
 *
 * @see https://www.jip-academy.com/
 */
public with sharing class JIP_ProjectTaskDetailController {
  // public JIP_ProjectTask__c task { get; set; }
  transient private JIP_ProjectTask__c privateTask;

  public static Integer taskGetterCount = 0;
  transient public JIP_ProjectTask__c task { 
    get {
      taskGetterCount++;
      System.debug('PROPERTY GET: task Call #' + taskGetterCount + ' SOQL: ' + Limits.getQueries());
      return privateTask;
    }
    set {
      privateTask = value; 
    }
  }

  // public List<JIP_TaskComment__c> comments { get; set; }
  transient private List<JIP_TaskComment__c> privateComments;

  public static Integer commentsGetterCount = 0;
  transient public List<JIP_TaskComment__c> comments { 
    get {
      commentsGetterCount++;
      System.debug('PROPERTY GET: comments Call #' + commentsGetterCount + ' SOQL: ' + Limits.getQueries());
      return privateComments;
    }
    set {
      privateComments = value; 
    }
  }

  public String newComment { get; set; }
  public Boolean isEditing { get; set; }
  public Boolean isCreateMode { get; set; }
  public String taskId { get; set; }
  public Id projectId { get; set; }

  // Quick-edit sidebar fields
  // public String editStatus { get; set; }
  private String privateEditStatus;
  public static Integer editStatusGetterCount = 0;
  public String editStatus { 
    get {
      editStatusGetterCount++;
      System.debug('PROPERTY GET: editStatus Call #' + editStatusGetterCount + ' SOQL: ' + Limits.getQueries());
      return privateEditStatus;
    }
    set {
      privateEditStatus = value; 
    }
  }

  // public Id editAssignee { get; set; }
  private Id privateEditAssignee;
  public static Integer editAssigneeGetterCount = 0;
  public Id editAssignee { 
    get {
      editAssigneeGetterCount++;
      System.debug('PROPERTY GET: editAssignee Call #' + editAssigneeGetterCount + ' SOQL: ' + Limits.getQueries());
      return privateEditAssignee;
    }
    set {
      privateEditAssignee = value; 
    }
  }

  public Date editStartDate { get; set; }
  public Date editDueDate { get; set; }

  // public String editMilestone { get; set; }
  private String privateEditMilestone;
  public static Integer editMilestoneGetterCount = 0;
  public String editMilestone { 
    get {
      editMilestoneGetterCount++;
      System.debug('PROPERTY GET: editMilestone Call #' + editMilestoneGetterCount + ' SOQL: ' + Limits.getQueries());
      return privateEditMilestone;
    }
    set {
      privateEditMilestone = value; 
    }
  }
  // public Decimal editEstimatedHours { get; set; }
  private Decimal privateEditEstimatedHours;
  public static Integer editEstimatedHoursGetterCount = 0;
  public Decimal editEstimatedHours { 
    get {
      editEstimatedHoursGetterCount++;
      System.debug('PROPERTY GET: editEstimatedHours Call #' + editEstimatedHoursGetterCount + ' SOQL: ' + Limits.getQueries());
      return privateEditEstimatedHours;
    }
    set {
      privateEditEstimatedHours = value; 
    }
  }

  // public Decimal editActualHours { get; set; }
  private Decimal privateEditActualHours;
  public static Integer editActualHoursGetterCount = 0;
  public Decimal editActualHours { 
    get {
      editActualHoursGetterCount++;
      System.debug('PROPERTY GET: editActualHours Call #' + editActualHoursGetterCount + ' SOQL: ' + Limits.getQueries());
      return privateEditActualHours;
    }
    set {
      privateEditActualHours = value; 
    }
  }

  // For rich text comment input
  public JIP_TaskComment__c newCommentObj { get; set; }

  // For notifying project members (comma-separated IDs)
  public String selectedMembersToNotify { get; set; }

  // For editing comment
  public Id editingCommentId { get; set; }
  public String editCommentBody { get; set; }

  public JIP_ProjectTaskDetailController() {
    selectedMembersToNotify = '';
    editingCommentId = null;
    editCommentBody = '';
    taskId = ApexPages.currentPage().getParameters().get('id');
    String pid = ApexPages.currentPage().getParameters().get('projectId');
    isEditing = false;
    isCreateMode = false;
    newComment = '';

    if (String.isNotBlank(pid)) {
      try {
        projectId = (Id) pid;
      } catch (Exception e) {
        projectId = null;
      }
    }

    // Initialize newCommentObj for rich text comment input
    newCommentObj = new JIP_TaskComment__c();

    if (String.isBlank(taskId) && projectId != null) {
      // CREATE MODE: no task id, but projectId provided
      isCreateMode = true;
      task = new JIP_ProjectTask__c(
        Project__c = projectId,
        TaskType__c = '基本操作',
        Status__c = '未対応',
        Priority__c = '中',
        StartDate__c = Date.today(),
        RegisteredBy__c = UserInfo.getName()
      );
      comments = new List<JIP_TaskComment__c>();
    } else {
      loadTask();
      loadComments();
    }
  }

  private void loadTask() {

    if (String.isBlank(taskId)) {
      return;
    }

    Boolean canReadSubject = Schema.SObjectType.JIP_ProjectTask__c.fields.Subject__c.isAccessible();

    List<JIP_ProjectTask__c> tasks = new List<JIP_ProjectTask__c>();

    if (canReadSubject) {
      
      tasks = [
        SELECT
          Id,
          Name,
          Project__c,
          Project__r.Name,
          Project__r.Name__c,
          TaskType__c,
          Subject__c,
          Assignee__c,
          Assignee__r.LastName__c,
          Assignee__r.FirstName__c,
          Assignee__r.Name,
          Status__c,
          Category__c,
          Priority__c,
          Milestone__c,
          StartDate__c,
          DueDate__c,
          EstimatedHours__c,
          ActualHours__c,
          Description__c,
          RegisteredBy__c,
          CreatedDate,
          LastModifiedDate
        FROM JIP_ProjectTask__c
        WHERE Id = :taskId
        LIMIT 1
      ];
      System.debug('User has access to read Subject__c.');
    } else {

        tasks = [
        SELECT
          Id,
          Name,
          Project__c,
          Project__r.Name,
          Project__r.Name__c,
          TaskType__c,
          Assignee__c,
          Assignee__r.LastName__c,
          Assignee__r.FirstName__c,
          Assignee__r.Name,
          Status__c,
          Category__c,
          Priority__c,
          Milestone__c,
          StartDate__c,
          DueDate__c,
          EstimatedHours__c,
          ActualHours__c,
          Description__c,
          RegisteredBy__c,
          CreatedDate,
          LastModifiedDate
        FROM JIP_ProjectTask__c
        WHERE Id = :taskId
        LIMIT 1
      ];

      System.debug('User does not have access to read Subject__c. Field excluded from query.');
    }
    if (!tasks.isEmpty()) {
      task = tasks[0];
      projectId = task.Project__c;
      editStatus = task.Status__c;
      editAssignee = task.Assignee__c;
      editStartDate = task.StartDate__c;
      editDueDate = task.DueDate__c;
      editMilestone = task.Milestone__c;
      editEstimatedHours = task.EstimatedHours__c;
      editActualHours = task.ActualHours__c;
    }
  }

  private void loadComments() {
    if (String.isBlank(taskId)) {
      comments = new List<JIP_TaskComment__c>();
      return;
    }
    comments = [
      SELECT Id, CommentBody__c, CommentBy__c, NotifiedMembers__c, CreatedDate
      FROM JIP_TaskComment__c
      WHERE ProjectTask__c = :taskId
      ORDER BY CreatedDate ASC
      LIMIT 200
    ];
      
    // Shows how much memory we have used so far
    System.debug('Current Heap Size: ' + Limits.getHeapSize() + ' bytes');

    // Shows the absolute maximum memory we are allowed to use
    System.debug('Max Heap Limit: ' + Limits.getLimitHeapSize() + ' bytes');
  }

  // ---------------------------------------------------------
  // 1. SYNCHRONOUS FLOW 
  // ---------------------------------------------------------
  // private void loadComments() {
  //   if (String.isBlank(taskId)) {
  //     comments = new List<JIP_TaskComment__c>();
  //     return;
  //   }
    
  //   comments = [
  //     SELECT Id, CommentBody__c, CommentBy__c, NotifiedMembers__c, CreatedDate
  //     FROM JIP_TaskComment__c
  //     WHERE ProjectTask__c = :taskId
  //     ORDER BY CreatedDate ASC
  //     LIMIT 200
  //   ];
    
  //   System.debug('--- SYNCHRONOUS METHOD FIRED ---');
  //   System.debug('Sync Current Heap Size: ' + Limits.getHeapSize() + ' bytes');
  //   System.debug('Sync Max Heap Limit: ' + Limits.getLimitHeapSize() + ' bytes'); 
    
  //   loadCommentsAsync(taskId);
  // }

  // ---------------------------------------------------------
  // 2. ASYNCHRONOUS FLOW 
  // ---------------------------------------------------------
  // @future
  // private static void loadComments(String asyncTaskId) {
  //   if (String.isBlank(asyncTaskId)) {
  //     return;
  //   }
    
  //   // We use a local list here because @future methods are static
  //   List<JIP_TaskComment__c> backgroundComments = [
  //     SELECT Id, CommentBody__c, CommentBy__c, NotifiedMembers__c, CreatedDate
  //     FROM JIP_TaskComment__c
  //     WHERE ProjectTask__c = :asyncTaskId
  //     ORDER BY CreatedDate ASC
  //     LIMIT 200
  //   ];
    
  //   System.debug('--- ASYNCHRONOUS METHOD FIRED ---');
  //   System.debug('Async Current Heap Size: ' + Limits.getHeapSize() + ' bytes');
  //   System.debug('Async Max Heap Limit: ' + Limits.getLimitHeapSize() + ' bytes'); 
  // }

  // Getters
  public String getProjectName() {
    if (task == null) {
      return '';
    }
    if (isCreateMode) {
      List<JIP_Project__c> projs = [
        SELECT Name, Name__c
        FROM JIP_Project__c
        WHERE Id = :projectId
        LIMIT 1
      ];
      if (!projs.isEmpty()) {
        return projs[0].Name__c != null ? projs[0].Name__c : projs[0].Name;
      }
      return '';
    }
    return task.Project__r.Name__c != null
      ? task.Project__r.Name__c
      : task.Project__r.Name;
  }

  public String getAssigneeName() {
    if (task == null || task.Assignee__c == null) {
      return '';
    }
    String n = '';
    if (task.Assignee__r.LastName__c != null) {
      n += task.Assignee__r.LastName__c;
    }
    if (task.Assignee__r.FirstName__c != null) {
      n += ' ' + task.Assignee__r.FirstName__c;
    }
    if (String.isBlank(n)) {
      n = task.Assignee__r.Name;
    }
    return n;
  }

  public String getAssigneeInitial() {
    String name = getAssigneeName();
    return String.isNotBlank(name) ? name.substring(0, 1) : '';
  }

  public String getCurrentUserName() {
    return UserInfo.getName();
  }

  public static Integer registeredByInitialGetterCount = 0;
  public String getRegisteredByInitial() {
    registeredByInitialGetterCount++;
    System.debug('METHOD GET: getRegisteredByInitial Call #' + registeredByInitialGetterCount + ' SOQL: ' + Limits.getQueries());
    if (task == null || String.isBlank(task.RegisteredBy__c)) {
      return '';
    }
    return task.RegisteredBy__c.substring(0, 1);
  }

  public static Integer statusOptionsGetterCount = 0;
  public List<SelectOption> getStatusOptions() {
    statusOptionsGetterCount++;
    System.debug('METHOD GET: getStatusOptions Call #' + statusOptionsGetterCount + ' SOQL BEFORE: ' + Limits.getQueries());
    List<SelectOption> opts = new List<SelectOption>();
    opts.add(new SelectOption('未対応', '未対応'));
    opts.add(new SelectOption('処理中', '処理中'));
    opts.add(new SelectOption('処理済み', '処理済み'));
    opts.add(new SelectOption('完了', '完了'));
    System.debug('METHOD GET: getStatusOptions Call #' + statusOptionsGetterCount + ' SOQL AFTER: ' + Limits.getQueries());
    return opts;
  }

  public static Integer assigneeOptionsGetterCount = 0;
  public List<SelectOption> getAssigneeOptions() {
    assigneeOptionsGetterCount++;
    System.debug('METHOD GET: getAssigneeOptions Call #' + assigneeOptionsGetterCount + ' SOQL BEFORE: ' + Limits.getQueries());
    List<SelectOption> opts = new List<SelectOption>();
    opts.add(new SelectOption('', '--'));
    List<JIP_Worker__c> workers = [
      SELECT Id, LastName__c, FirstName__c, Name
      FROM JIP_Worker__c
      WHERE EmploymentStatus__c != '退職済'
      ORDER BY LastName__c ASC
      LIMIT 200
    ];
    for (JIP_Worker__c w : workers) {
      String label = '';
      if (w.LastName__c != null) {
        label += w.LastName__c;
      }
      if (w.FirstName__c != null) {
        label += ' ' + w.FirstName__c;
      }
      if (String.isBlank(label)) {
        label = w.Name;
      }
      opts.add(new SelectOption(w.Id, label));
    }
    System.debug('METHOD GET: getAssigneeOptions Call #' + assigneeOptionsGetterCount + ' SOQL AFTER: ' + Limits.getQueries());
    return opts;
  }

  // Get project members for comment notification
  public static Integer notifyMemberOptionsGetterCount = 0;
  public List<SelectOption> getNotifyMemberOptions() {
    notifyMemberOptionsGetterCount++;
    System.debug('METHOD GET: getNotifyMemberOptions Call #' + notifyMemberOptionsGetterCount + ' SOQL BEFORE: ' + Limits.getQueries());
    List<SelectOption> opts = new List<SelectOption>();
    if (projectId == null) {
      return opts;
    }
    List<JIP_ProjectMember__c> members = [
      SELECT
        Id,
        Worker__c,
        Worker__r.Name,
        Worker__r.LastName__c,
        Worker__r.FirstName__c
      FROM JIP_ProjectMember__c
      WHERE Project__c = :projectId
      ORDER BY Worker__r.LastName__c ASC
      LIMIT 50
    ];
    for (JIP_ProjectMember__c m : members) {
      String label = '';
      if (m.Worker__r.LastName__c != null) {
        label += m.Worker__r.LastName__c;
      }
      if (m.Worker__r.FirstName__c != null) {
        label += ' ' + m.Worker__r.FirstName__c;
      }
      if (String.isBlank(label)) {
        label = m.Worker__r.Name;
      }
      opts.add(new SelectOption(m.Worker__c, label));
    }
    System.debug('METHOD GET: getNotifyMemberOptions Call #' + notifyMemberOptionsGetterCount + ' SOQL AFTER: ' + Limits.getQueries());
    return opts;
  }

  // Actions
  public PageReference goBackToList() {
    PageReference pr = Page.JIP_ProjectTaskPage;
    if (projectId != null) {
      pr.getParameters().put('projectId', String.valueOf(projectId));
    }
    pr.setRedirect(true);
    return pr;
  }

  public PageReference saveCreate() {
    if (task == null) {
      return null;
    }
    try {
      insert task;
      // Redirect to the newly created task detail page
      PageReference pr = Page.JIP_ProjectTaskDetailPage;
      pr.getParameters().put('id', task.Id);
      pr.setRedirect(true);
      return pr;
    } catch (Exception e) {
      addError('登録エラー: ' + e.getMessage());
      return null;
    }
  }

  public void cancelCreate() {
    // Just redirect back to task list
  }

  public PageReference cancelCreateRedirect() {
    return goBackToList();
  }

  public void toggleEdit() {
    isEditing = !isEditing;
  }

  public void saveQuickEdit() {
    if (task == null) {
      return;
    }
    try {
      task.Status__c = editStatus;
      task.Assignee__c = editAssignee;
      task.StartDate__c = editStartDate;
      task.DueDate__c = editDueDate;
      task.Milestone__c = editMilestone;
      task.EstimatedHours__c = editEstimatedHours;
      task.ActualHours__c = editActualHours;
      update task;
      addSuccess('課題を更新しました。');
      loadTask();
    } catch (Exception e) {
      addError('更新エラー: ' + e.getMessage());
    }
  }

  public void saveFullEdit() {
    if (task == null) {
      return;
    }
    try {
      update task;
      isEditing = false;
      addSuccess('課題を更新しました。');
      loadTask();
    } catch (Exception e) {
      addError('更新エラー: ' + e.getMessage());
    }
  }

  public void cancelEdit() {
    isEditing = false;
    loadTask();
  }

  public void setStatusInProgress() {
    if (task == null) {
      return;
    }
    try {
      task.Status__c = '処理中';
      update task;
      addSuccess('状態を「処理中」に変更しました。');
      loadTask();
    } catch (Exception e) {
      addError('更新エラー: ' + e.getMessage());
    }
  }

  public void setStatusResolved() {
    if (task == null) {
      return;
    }
    try {
      task.Status__c = '処理済み';
      update task;
      addSuccess('状態を「処理済み」に変更しました。');
      loadTask();
    } catch (Exception e) {
      addError('更新エラー: ' + e.getMessage());
    }
  }

  public void assignToMe() {
    System.debug('ACTION START: assignToMe SOQL: ' + Limits.getQueries());
    if (task == null) {
      return;
    }
    try {
      // Find worker matching current user name
      String currentUserId = UserInfo.getUserId();

      List<JIP_Worker__c> workers = [
        SELECT Id, LastName__c
        FROM JIP_Worker__c 
        WHERE User__c = :currentUserId 
        LIMIT 1
      ];

      if (!workers.isEmpty()) {
        JIP_Worker__c matchedWorker = workers[0];

        task.Assignee__c = matchedWorker.Id;
        editAssignee = matchedWorker.Id;

        if (task.Id != null) {
            // VIEW/EDIT MODE: Task exists, save immediately
            update task;
            addSuccess('担当者を自分（' + matchedWorker.LastName__c + '）に設定しました。');
            loadTask(); 
        } else {
            // CREATE MODE: Task is new, just update the screen
            addSuccess('担当者に自分（' + matchedWorker.LastName__c + '）を選択しました。保存すると確定します。');
        }
      } else {
        addError('現在のユーザー名（' + UserInfo.getName() + '）に一致するワーカーが見つかりません。');
      }
    } catch (Exception e) {
      addError('更新エラー: ' + e.getMessage());
    }
    System.debug('ACTION END: assignToMe SOQL: ' + Limits.getQueries());
  }

  public static Integer commentCount = 0;
  public void addComment() {
    System.debug('ACTION START: addComment SOQL: ' + Limits.getQueries());
    if (
      newCommentObj == null ||
      String.isBlank(newCommentObj.CommentBody__c) ||
      String.isBlank(taskId)
    ) {
      return;
    }
    try {

      // 1. Build notified members display string and collect standard User IDs
      String notifiedNames = '';
      String notifiedMemberIds;
      Set<Id> targetUserIds = new Set<Id>();

      if (String.isNotBlank(selectedMembersToNotify)) {

        notifiedMemberIds = selectedMembersToNotify;
        List<String> memberIds = selectedMembersToNotify.split(',');

        // ADD User__c to the query to link Workers to actual Salesforce Users
        List<JIP_Worker__c> workers = [
          SELECT Id, Name, FirstName__c, LastName__c, User__c
          FROM JIP_Worker__c
          WHERE Id IN :memberIds
        ];

        List<String> names = new List<String>();

        for (JIP_Worker__c w : workers) {

          String n = '';

          if (w.LastName__c != null) n += w.LastName__c;
          if (w.FirstName__c != null) n += ' ' + w.FirstName__c;
          
          if (String.isBlank(n)) n = w.Name;

          names.add(n);

          // Collect the actual Salesforce User ID for the Bell/Email API
          if (w.User__c != null) {
            targetUserIds.add(w.User__c);
          }

        }

        notifiedNames = String.join(names, ', ');

      }

      // 2. Perform Comment Data Manipulation Language (DML)
      JIP_TaskComment__c c = new JIP_TaskComment__c(
        ProjectTask__c = taskId,
        CommentBody__c = newCommentObj.CommentBody__c,
        CommentBy__c = UserInfo.getName(),
        NotifiedMembers__c = notifiedNames,
        NotifiedMemberIds__c = notifiedMemberIds
      );
      insert c;
      // for (Integer i = 0; i < 30; i++) {
      //   commentCount++;
      //   String commentBody = newCommentObj.CommentBody__c + ' Number - ' + commentCount;
      //   JIP_TaskComment__c c = new JIP_TaskComment__c(
      //     ProjectTask__c = taskId,
      //     CommentBody__c = commentBody,
      //     CommentBy__c = UserInfo.getName(),
      //     NotifiedMembers__c = notifiedNames,
      //     NotifiedMemberIds__c = notifiedMemberIds
      //   );
      //   insert c;
      // }


      // 3. Dispatch Notifications via the Engine
      if (!targetUserIds.isEmpty()) {
        sendNotifications(targetUserIds, task.Id, task.Subject__c, newCommentObj.CommentBody__c);
      }

      // 4. Reset State
      newCommentObj = new JIP_TaskComment__c();
      selectedMembersToNotify = '';
      addSuccess('コメントを登録しました。');
      loadComments();

    } catch (Exception e) {
      addError('コメントエラー: ' + e.getMessage());
    }
    System.debug('ACTION END: addComment SOQL: ' + Limits.getQueries());
  }

  /**
   * Dispatches both Bell (CustomNotification) and Email alerts to mentioned users.
   */
  private void sendNotifications(Set<Id> userIds, Id targetRecordId, String taskName, String commentBody) {
    if (userIds.isEmpty()) return;

    // --- 1. Bell Notification (Messaging.CustomNotification) ---
    try {

      CustomNotificationType notifType = [
        SELECT Id FROM CustomNotificationType 
        WHERE DeveloperName = 'Task_Notification' 
        LIMIT 1
      ];

      Messaging.CustomNotification bellNotif = new Messaging.CustomNotification();
      bellNotif.setTitle('メンションされました: ' + taskName); // "You were mentioned in:"

      // Strip HTML tags if CommentBody__c is Rich Text, and abbreviate to avoid limit exceptions
      String plainTextBody = commentBody.stripHtmlTags();
      bellNotif.setBody(plainTextBody.abbreviate(250));

      bellNotif.setNotificationTypeId(notifType.Id);
      bellNotif.setTargetId(targetRecordId); // Enables deep-linking when clicked


      // Convert Set<Id> to Set<String> to satisfy the method signature
      Set<String> recipientIds = new Set<String>();
      for (Id uId : userIds) {
          recipientIds.add(String.valueOf(uId));
      }
      bellNotif.send(recipientIds);

    } catch (Exception e) {
      System.debug('Bell Notification Error: ' + e.getMessage());
    }

    // --- 2. External Gmail/Email Delivery (Messaging.SingleEmailMessage) ---
    try {

      // Only send emails to active users with valid email addresses
      List<User> usersToEmail = [
        SELECT Id, Email 
        FROM User 
        WHERE Id IN :userIds AND IsActive = true AND Email != null
      ];

      List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();

      for (User u : usersToEmail) {
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setTargetObjectId(u.Id);
        mail.setSaveAsActivity(false); // Do not log as a task on the User record
        mail.setSubject('[Tickets Management] メンションされました: ' + taskName);
        
        // Construct basic deep-link for the email body
        String pagePath = Page.JIP_ProjectTaskDetailPage.getUrl();
        String recordUrl = URL.getOrgDomainURL().toExternalForm() + pagePath + '?id=' + targetRecordId;
        String emailBody = '以下のタスクでメンションされました。\n\n' 
                         + 'タスク名: ' + taskName + '\n'
                         + 'コメント内容:\n' + commentBody.stripHtmlTags() + '\n\n'
                         + 'リンク: ' + recordUrl;
        
        mail.setPlainTextBody(emailBody);
        emails.add(mail);
      }

      if (!emails.isEmpty()) {
        // false parameter ensures partial success if one email fails
        Messaging.sendEmail(emails, false); 
      }

    } catch (Exception e) {
      System.debug('Email Notification Error: ' + e.getMessage());
    }
  }

  public void startEditComment() {
    String cId = ApexPages.currentPage().getParameters().get('commentId');
    if (String.isBlank(cId))
      return;
    for (JIP_TaskComment__c c : comments) {
      if (c.Id == cId) {
        editingCommentId = c.Id;
        editCommentBody = c.CommentBody__c;
        break;
      }
    }
  }

  public void saveEditComment() {
    System.debug('ACTION START: saveEditComment SOQL: ' + Limits.getQueries());
    if (editingCommentId == null || String.isBlank(editCommentBody)) {
        editingCommentId = null;
        editCommentBody = '';
        return;
    }

    try {
        // Fetch current record
        JIP_TaskComment__c c = [
            SELECT Id, CommentBody__c, CommentBy__c, NotifiedMemberIds__c, NotifiedMembers__c 
            FROM JIP_TaskComment__c 
            WHERE Id = :editingCommentId 
            LIMIT 1
        ];

        if (c.CommentBy__c != UserInfo.getName()) {
            addError('他のユーザーのコメントは編集できません。');
            return;
        }

        // Initialize Sets
        Set<String> oldIds = new Set<String>();
        if (String.isNotBlank(c.NotifiedMemberIds__c)) {
            oldIds = new Set<String>(c.NotifiedMemberIds__c.split(','));
        }

        Set<String> newIds = new Set<String>();
        Set<Id> targetUserIds = new Set<Id>();
        List<String> allMemberNames = new List<String>();

        if (String.isNotBlank(selectedMembersToNotify)) {
            newIds = new Set<String>(selectedMembersToNotify.split(','));

            // Query ALL workers in the new selection to sync Names and find Newcomers
            List<JIP_Worker__c> currentWorkers = [
                SELECT Id, Name, FirstName__c, LastName__c, User__c 
                FROM JIP_Worker__c 
                WHERE Id IN :newIds
            ];

            for (JIP_Worker__c w : currentWorkers) {
                // Generate Formatted Name for UI
                String n = '';
                if (w.LastName__c != null) n += w.LastName__c;
                if (w.FirstName__c != null) n += ' ' + w.FirstName__c;
                if (String.isBlank(n)) n = w.Name;
                allMemberNames.add(n);

                // DIFF LOGIC: Only add to notification list if they weren't notified previously
                if (!oldIds.contains(w.Id) && w.User__c != null) {
                    targetUserIds.add(w.User__c);
                }
            }
        }

        // Update Record Fields
        c.CommentBody__c = editCommentBody;
        c.NotifiedMemberIds__c = selectedMembersToNotify; // Sync raw IDs
        c.NotifiedMembers__c = String.join(allMemberNames, ', '); // Sync Display Names

        update c;

        // Dispatch Notifications to new people only
        if (!targetUserIds.isEmpty()) {
            sendNotifications(targetUserIds, task.Id, task.Subject__c, '[編集] ' + c.CommentBody__c);
        }

        // Cleanup and UI Refresh
        editingCommentId = null;
        editCommentBody = '';
        selectedMembersToNotify = ''; 
        addSuccess('コメントを更新しました。');
        loadComments();

    } catch (Exception e) {
        addError('コメント更新エラー: ' + e.getMessage());
    }
    System.debug('ACTION END: saveEditComment SOQL: ' + Limits.getQueries());
  }

  public void cancelEditComment() {
    editingCommentId = null;
    editCommentBody = '';
  }

  public PageReference deleteTask() {
    if (task == null) {
      return null;
    }
    try {
      Id projectId = task.Project__c;
      delete task;
      PageReference pr = Page.JIP_ProjectTaskPage;
      pr.getParameters().put('id', task.Id);
      pr.setRedirect(true);
      return pr;
    } catch (Exception e) {
      addError('削除エラー: ' + e.getMessage());
      return null;
    }
  }

  private void addSuccess(String msg) {
    ApexPages.addMessage(
      new ApexPages.Message(ApexPages.Severity.CONFIRM, msg)
    );
  }

  private void addError(String msg) {
    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, msg));
  }
}