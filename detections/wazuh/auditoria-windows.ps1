# Políticas de auditoria habilitadas na máquina vítima (executar como administrador)
$subcategorias = 'Logon', 'Logoff', 'Account Lockout', 'Special Logon', 'User Account Management',
    'Security Group Management', 'Other Object Access Events', 'Process Creation', 'Audit Policy Change'

foreach ($s in $subcategorias) {
    auditpol /set /subcategory:"$s" /success:enable /failure:enable
}
