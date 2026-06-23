function deployPulseq(file, host, user, port)
%DEPLOYPULSEQ  Copy a Pulseq file to the console and trigger install.
%
%   deployPulseq(file, host, user)            – default port 22
%   deployPulseq(file, host, user, port)      – custom port (e.g. 2222)
%
% EXAMPLES
%   % Standard scanner on default SSH port
%   deployPulseq('pulseq.tar', 'ge-console.local', 'guest')
%
%   % Test VM that forwards SSH on port 2222
%   deployPulseq('pulseq.tar', '127.0.0.1', 'guest', 2222)
%
% REQUIREMENTS
%   • Windows 10/11 with OpenSSH client in PATH  (or Git-for-Windows)
%   • On the remote side:
%       /home/<user>/pulseq/tmp/
%       /home/<user>/pulseq/move_pulseq_files.sh
%       /home/<user>/pulseq/update_pge_entry.sh

% ----- handle optional port ---------------------------------------------
if nargin < 4 % In case no port number parsed, we use a home_path path suitable for the MR scanner console 
    scpPortOpt = "";           % scp default = 22
    sshPortOpt = "";
    home_path = '/export/home';
else
    portStr    = string(port);
    scpPortOpt = "-P " + portStr;   % scp uses capital -P
    sshPortOpt = "-p " + portStr;   % ssh uses lower-case -p
    home_path = '/home';
end

% To determine whether tv6 (.tar) or pge2 (.pge) sequence is being
% deployed
[~,~,fileext] = fileparts(file);



if strcmp(fileext, '.pge')

    % ----- 1️⃣ copy the file (prompts for password, unless SSH keypair is used) -----------------------
    scpCmd = sprintf('scp %s "%s" %s@%s:%s/%s/pulseq/sequence_files/v7/sequences/', ...
                     scpPortOpt, file, user, host, home_path, user);
    assert(system(scpCmd) == 0, 'SCP failed.');

    % ----- 2️⃣ run the remote deploy script (prompts again) ------------------
    sshCmd = sprintf('ssh %s %s@%s %s/%s/pulseq/update_pge_entry.sh %s', ...
                     sshPortOpt, user, host, home_path, user, file);
    assert(system(sshCmd) == 0, 'Remote deployment script failed.');
    disp('Pulseq sequences deployed successfully.');

elseif strcmp(fileext, '.tar')
    % ----- 1️⃣ copy the file (prompts for password, unless SSH keypair is used) -----------------------
    scpCmd = sprintf('scp %s "%s" %s@%s:%s/%s/pulseq/tmp/', ...
                     scpPortOpt, file, user, host, home_path, user);
    assert(system(scpCmd) == 0, 'SCP failed.');

    % ----- 2️⃣ run the remote deploy script (prompts again) ------------------
    sshCmd = sprintf('ssh %s %s@%s %s/%s/pulseq/move_pulseq_files.sh', ...
                     sshPortOpt, user, host, home_path, user);
    assert(system(sshCmd) == 0, 'Remote deployment script failed.');
    disp('Pulseq sequences deployed successfully.');

end
end