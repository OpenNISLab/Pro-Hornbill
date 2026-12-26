function [results, reference, queries] = run_hornbill(split)
%RUN_HORNBILL Match paired DPV traces to the published reference library.
%   run_hornbill('demo') classifies one pair. Use 'test' for all 45 pairs.
%   [results, reference, queries] also returns the two feature tables.
if nargin == 0
    split = 'demo';
end
split = char(split);
if ~ismember(string(split), ["demo","test"])
    error('Hornbill:Split','Choose demo or test.');
end
root = fullfile(fileparts(fileparts(mfilename('fullpath'))),'00_hornbill_dataset');
reference = fingerprints(fullfile(root,'reference'));
queries = fingerprints(fullfile(root,split));

% Original rule: minimize the sum of absolute differences in the two channels.
index = zeros(height(queries),1);
distance = zeros(height(queries),1);
for i = 1:height(queries)
    d = abs(reference.B_A - queries.B_A(i)) + abs(reference.D_A - queries.D_A(i));
    [distance(i),index(i)] = min(d);
    if nnz(d == distance(i)) > 1
        error('Hornbill:Tie','Ambiguous fingerprint for %s at %g mol/L.', ...
            queries.Pesticide(i), queries.MolPerL(i));
    end
end
results = table(queries.Pesticide, queries.MolPerL, reference.Pesticide(index), ...
    reference.MolPerL(index), distance, 'VariableNames', ...
    {'Pesticide','MolPerL','PredictedPesticide','PredictedMolPerL','Distance_A'});
results.TypeMatch = results.Pesticide == results.PredictedPesticide;
results.JointMatch = results.TypeMatch & (results.MolPerL == results.PredictedMolPerL);
if strcmp(split,'demo')
    disp(results)
else
    disp('Rows with a type or concentration mismatch')
    disp(results(~results.JointMatch,:))
end
n = height(results);
fprintf('Pesticide type: %d/%d (%.2f%%)\n',sum(results.TypeMatch),n,100*mean(results.TypeMatch));
fprintf('Type and concentration: %d/%d (%.2f%%)\n',sum(results.JointMatch),n,100*mean(results.JointMatch));
end

function features = fingerprints(folder)
% Pair channels by pesticide and concentration, independent of directory order.
codes = ["ace","ani","chl","dim","gly","ipr","met","pro","tri"];
levels = [7 9 11 13 15];
[~,name] = fileparts(folder);
if strcmp(name,'demo')
    codes = "ace";
    levels = 7;
end
n = numel(codes)*numel(levels);
pesticide = strings(n,1);
concentration = zeros(n,1);
delta = zeros(n,2);
row = 0;
for code = codes
    b = fullfile(folder,code,'b');
    d = fullfile(folder,code,'d');
    blank = [last_peak(fullfile(b,'blank.txt')),last_peak(fullfile(d,'blank.txt'))];
    for exponent = levels
        row = row + 1;
        file = sprintf('1e-%02d.txt',exponent);
        peak = [last_peak(fullfile(b,file)),last_peak(fullfile(d,file))];
        delta(row,:) = max(0,blank - peak);
        pesticide(row) = code;
        concentration(row) = str2double(sprintf('1e-%d',exponent));
    end
end
features = table(pesticide,concentration,delta(:,1),delta(:,2), ...
    'VariableNames',{'Pesticide','MolPerL','B_A','D_A'});
end

function peak = last_peak(path)
% Instrument exports have variable-length metadata before the two columns.
lines = readlines(path);
header = find(strtrim(lines) == "Potential/V, Current/A",1);
if isempty(header)
    error('Hornbill:Header','Missing DPV header in %s.',path);
end
values = strtrim(lines(header+1:end));
values = values(values ~= "");
samples = str2double(split(values,','));
if size(samples,2) ~= 2 || size(samples,1) < 3 || any(~isfinite(samples(:)))
    error('Hornbill:Samples','Invalid potential/current values in %s.',path);
end
peaks = findpeaks(samples(:,2));
if isempty(peaks)
    error('Hornbill:Peak','No current peak found in %s.',path);
end
peak = peaks(end);
end
