function createUnitTestHarness()
    % Automated harness and baseline test manager creation for each subsystem (R2018b compatible)
    % Test manager files are placed in the same directory as the model

    modelName = 'Cell_Monitoring_V1_2016b';
    parentPath = 'Cell_Monitoring_V1_2016b/Cell_Monitoring/Current_Monitoring';

    % Locate the model directory
    modelInfo = which([modelName '.slx']);
    if isempty(modelInfo)
        error('Model file %s.slx not found in MATLAB path.', modelName);
    end
    [modelDir, ~, ~] = fileparts(modelInfo);

    if isempty(find_system('Name', modelName))
        load_system(modelName);
    end

    subsystems = find_system(parentPath, 'BlockType', 'SubSystem');
    
    for k = 1:length(subsystems)
        subsystemPath = subsystems{k};
        [~, subName] = fileparts(subsystemPath);

        sanitizedName = regexprep(subName, '[^a-zA-Z0-9_]', '_');
        if ~isempty(sanitizedName) && isstrprop(sanitizedName(1), 'digit')
            sanitizedName = ['subsystem_' sanitizedName];
        end

        harnessName = [sanitizedName '_harness'];

        % Delete existing harnesses for this subsystem
        harnessInfo = sltest.harness.find(subsystemPath);
        for h = 1:length(harnessInfo)
            if strcmp(harnessInfo(h).name, harnessName)
                fprintf('Deleting existing harness "%s" for subsystem "%s"\n', harnessName, subsystemPath);
                sltest.harness.delete(subsystemPath, harnessName);
            end
        end

        % Create a new harness
        try
            sltest.harness.create(subsystemPath, ...
                'Name', harnessName, ...
                'SaveExternally', true, ...
                'Source', 'Test Sequence', ...
                'Sink', 'Test Assessment', ...
                'SeparateAssessment', true);
            fprintf('Harness "%s" created for subsystem "%s"\n', harnessName, subsystemPath);
        catch ME
            fprintf('ERROR for subsystem "%s": %s\n', subsystemPath, ME.message);
            continue; % Skip this unit if harness creation fails
        end

        % Save test manager file in model directory
        tmFileName = fullfile(modelDir, [sanitizedName '_TM.mldatx']);

        sltest.testmanager.clear; % Clear workspace for a fresh file

        % ---- R2018b COMPATIBLE SECTION ----
        testFile = sltest.testmanager.TestFile([sanitizedName '_TM']);
        testSuite = testFile.createTestSuite(['BaselineSuite_' sanitizedName]);
        testCase = testSuite.createTestCase('baseline', ['Baseline_' sanitizedName]);
        
        % MUST specify Model before linking harness in R2018b
        setProperty(testCase, 'Model', modelName, 'HarnessName', harnessName, 'HarnessOwner', subsystemPath);
        
        sltest.testmanager.save(testFile, tmFileName);
        fprintf('Test Manager "%s" saved to: %s\n', [sanitizedName '_TM'], tmFileName);
    end
end