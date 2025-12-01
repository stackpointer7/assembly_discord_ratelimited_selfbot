extern strlen
extern sprintf
extern time
extern srand
extern rand
extern usleep
extern system
global main
section .text
create_request:
mov rbx, rdi
lea rsi, [rel change_banner_color]
cmp rdi, rsi
jne skip
xor edi, edi
call time
mov rdi, rax
call srand
call rand
xor edx, edx
mov ecx, 16777215
div ecx
mov rsi, rbx
lea rdi, [rel temp]
call sprintf
lea r8, [rel temp]
mov rdi, r8
jmp skippy
skip:
call strlen
mov r8, rbx
skippy:
lea rcx, [rel token]
mov rdx, rax
lea rsi, [rel request]
lea rdi, [rel command]
call sprintf
lea rdx, [rel command]
lea rsi, [rel final]
lea rdi, [rel final_command]
call sprintf
lea rdi, [rel final_command]
call system
ret
; make sure the token is entered into ./token like this: echo -ne "YOUR_TOKEN_HERE\x00" > token
main:
sub rsp, 8
xor edx, edx
xor esi, esi
lea rdi, [rel token_path]
mov eax, 2
syscall
mov rbx, rax
mov edx, 2
xor esi, esi
mov edi, eax
mov eax, 8
syscall
push rax
xor edx, edx
xor esi, esi
mov eax, 8
syscall
pop rdx
lea rsi, [rel token]
xor eax, eax
syscall
mov rdi, rbx
mov eax, 3
syscall
xor ecx, ecx
dec rcx
loop:
inc rcx
push rcx
mov rdi, [commands + rcx * 8]
call create_request
mov edi, 100000
call usleep
pop rcx
cmp rcx, 3
jne loop
xor ecx, ecx
jmp loop
section .bss
temp resb 4096
token resb 4096
command resb 4096
final_command resb 4096
section .data
token_path db "token", 0
final db "printf '%s' | openssl s_client -connect discord.com:443 -quiet > /dev/null 2>&1", 0
request db "PATCH /api/v9/users/", 0x40, "me/profile HTTP/1.1", 13, 10, "Host: discord.com", 13, 10, "Content-Length: %d", 13, 10, "Authorization: %s", 13, 10, "Content-Type: application/json", 13, 10, "Connection: close", 13, 10, 13, 10, "%s", 0
change_banner_color db "{", 34, "accent_color", 34, ":%d}", 0
online_status db "{", 34, "settings", 34, ":", 34, "WjIKCAoGb25saW5lEh0KDHhvciBlYXgsIGVheBoE8J+NgCmdzj86mAEAACoHCK3Fhp2tMw==", 34, "}", 0
idle_status db "{", 34, "settings", 34, ":", 34, "WjAKBgoEaWRsZRIdCgx4b3IgZWF4LCBlYXgaBPCfjYApnc4/OpgBAAAqBwj06P2crTM=", 34, "}", 0
dnd_status db "{", 34, "settings", 34, ":", 34, "IpYCClDBW0GAQAIEgAAAIIAAAIAAKAAAIgBgAEgwAAABAABgIJGICAhEIG2AgWAAQADAMQABAAAIEAGAAAAEBIAAtAAAnypIAJCAA7BAEdAIECCIARIaChgyMDI1LTEwLTMwVDA3OjAxOjAwLjAwMFoxqxDCJYJK4hM6EAimAxILCC8Q4oTI1aczIAM6EAjUAxILCAQQ7cSt8qIzIAI6EAjVAxILCAQQ2pnu9qIzIAE6DgiSBBIJEPf0+Y6nMyAFOhgIlAQSExD47eSoozMYjKCIpI+IhPETIAI6FAiuBBIPCJXJpcgGENTSw+WkMyACOhAItAQSCwgCEK2Tg8OWMyABOgUI2AQSADoOCOAEEgkQgq7Rx6ozIAVaLwoFCgNkbmQSHQoMeG9yIGVheCwgZWF4GgTwn42AKZ3OPzqYAQAAKgcIztmSna0z", 34, "}", 0
commands dq change_banner_color, online_status, idle_status, dnd_status
