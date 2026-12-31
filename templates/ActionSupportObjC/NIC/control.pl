my $name = NIC->prompt("ACTIONNAME", "Action name, as shown in the pickers", {default => NIC->variable("FULLPROJECTNAME")});

# The end of the action's identifier: "My Action" becomes "myaction".
my $id = lc($name);
$id =~ s/[^a-z0-9]//g;
NIC->variable("ACTIONID") = $id ne "" ? $id : "action";

# The name goes in Info.plist, which is XML.
$name =~ s/&/&amp;/g;
$name =~ s/</&lt;/g;
NIC->variable("ACTIONNAME") = $name;
