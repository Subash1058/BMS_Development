function subsysNames = fetchSubsystemNames()
    % Fetches all subsystem names under a specific path
    % Path: 'Cell_Monitoring_V1_2016b/Cell_Monitoring/Current_Monitoring'
    
    parentPath = 'Cell_Monitoring_V1_2016b/Cell_Monitoring/Current_Monitoring';
    modelName = 'Cell_Monitoring_V1_2016b';

    % Ensure the model is loaded
    if isempty(find_system('Name', modelName))
        load_system(modelName);
    end
    
    % Find all subsystems at any depth under the parent subsystem
    subsystems = find_system(parentPath, 'BlockType', 'SubSystem');
    
    % Extract and display only the names, not full paths
    subsysNames = get_param(subsystems, 'Name');
    
    % Display names
    disp('Subsystems inside:');
    disp(parentPath);
    for k = 1:length(subsysNames)
        fprintf('\t%d: %s\n', k, subsysNames{k});
    end
end