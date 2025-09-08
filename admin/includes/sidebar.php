<div class="sidebar">
    <div class="sidebar-header">
        <h4>MTW Admin</h4>
    </div>
    <ul class="sidebar-nav">
        <li class="nav-item">
            <a class="nav-link active" href="index.php">
                <i class="fas fa-tachometer-alt"></i> Dashboard
            </a>
        </li>
        
        <li class="nav-item">
            <a class="nav-link" data-bs-toggle="collapse" href="#membersMenu">
                <i class="fas fa-users"></i> Members <i class="fas fa-chevron-down float-end"></i>
            </a>
            <div class="collapse" id="membersMenu">
                <ul class="nav flex-column ms-3">
                    <li class="nav-item">
                        <a class="nav-link" href="modules/members/index.php">All Members</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="modules/members/add.php">Add Member</a>
                    </li>
                </ul>
            </div>
        </li>
        
        <li class="nav-item">
            <a class="nav-link" data-bs-toggle="collapse" href="#complaintsMenu">
                <i class="fas fa-exclamation-triangle"></i> Complaints <i class="fas fa-chevron-down float-end"></i>
            </a>
            <div class="collapse" id="complaintsMenu">
                <ul class="nav flex-column ms-3">
                    <li class="nav-item">
                        <a class="nav-link" href="modules/complaints/index.php">All Complaints</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="modules/complaints/add.php">Add Complaint</a>
                    </li>
                </ul>
            </div>
        </li>
        
        <li class="nav-item">
            <a class="nav-link" data-bs-toggle="collapse" href="#messagesMenu">
                <i class="fas fa-envelope"></i> Messages <i class="fas fa-chevron-down float-end"></i>
            </a>
            <div class="collapse" id="messagesMenu">
                <ul class="nav flex-column ms-3">
                    <li class="nav-item">
                        <a class="nav-link" href="modules/messages/index.php">All Messages</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="modules/messages/add.php">Send Message</a>
                    </li>
                </ul>
            </div>
        </li>
        
        <li class="nav-item">
            <a class="nav-link" data-bs-toggle="collapse" href="#adminsMenu">
                <i class="fas fa-user-shield"></i> Admins <i class="fas fa-chevron-down float-end"></i>
            </a>
            <div class="collapse" id="adminsMenu">
                <ul class="nav flex-column ms-3">
                    <li class="nav-item">
                        <a class="nav-link" href="modules/admins/index.php">All Admins</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="modules/admins/add.php">Add Admin</a>
                    </li>
                </ul>
            </div>
        </li>
        
        <li class="nav-item">
            <a class="nav-link" href="settings.php">
                <i class="fas fa-cog"></i> Settings
            </a>
        </li>
    </ul>
</div>
