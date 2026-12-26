function test_hornbill()
%TEST_HORNBILL Check all 45 predictions and the one-pair demonstration.
here = fileparts(mfilename('fullpath'));
[actual, ref, queries] = run_hornbill('test');
expected = readtable(fullfile(here,'expected_predictions.csv'),'TextType','string');
assert(height(actual)==45 && height(ref)==45 && height(queries)==45);
assert(isequal(actual.Pesticide,expected.Pesticide));
assert(isequal(actual.PredictedPesticide,expected.PredictedPesticide));
assert(isequal(actual.MolPerL,expected.MolPerL));
assert(isequal(actual.PredictedMolPerL,expected.PredictedMolPerL));
assert(all(abs(actual.Distance_A - expected.Distance_A) < 1e-15));
assert(all(actual.TypeMatch == expected.TypeMatch));
assert(all(actual.JointMatch == expected.JointMatch));
assert(sum(actual.TypeMatch)==42 && sum(actual.JointMatch)==41);
demo = run_hornbill('demo');
assert(isequal(demo,actual(actual.Pesticide=="ace" & actual.MolPerL==1e-7,:)));
disp('All Hornbill checks passed.')
end
