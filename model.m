function model(inDir)   
    images = dir(fullfile(inDir,'*.png')); % only change '*.png' to correct image type
    binaryFile = zeros(1024,1024,length(images));
    for l = 1:length(images)
        image_loc = strcat(inDir,'/', images(l).name); 
        % open images and binarize
        bw = imread(image_loc);
        if ndims(bw) > 2 
            bw = rgb2gray(bw);
        end
        bw = imbinarize(bw);
        nz = nnz(bw); %white pixels
        if nz > (numel(bw)-nz) %if background is white
            bw = ~bw;
        end
        bw = blur(bw);
        binaryFile(:,:,l) = bw; 
    end

    binaryFile = smooth3(binaryFile); 
    [x,y,z] = meshgrid(1:size(binaryFile,2),1:size(binaryFile,1),1:size(binaryFile,3)); 
    
    v_scale = 5/36; % thickness / slices
    % how many pixels = 1 unit of measure (micron)
    p_scale = 3.55; % from scale bar on zstack
    
    % how many pixels between each slice
    scale = v_scale * p_scale; 
    
    z=z*scale;
    
    [faces,verts] = isosurface(x,y,z,binaryFile,0.5); 
    % Creates a surface between 1's and 0's. 
    p = patch('Vertices', verts, 'Faces', faces, ...  
        'FaceColor','interp', ...  
        'edgecolor', 'interp'); 
    % Remove the color 
    p.FaceColor = 'none'; 
    % Leave color on the edges 
    p.FaceVertexAlphaData = 0.2;

    p.EdgeColor = 'black'; 
    p.FaceAlpha = 'flat' ; 
    % Figure 3 is figure 2 stacked repeatedly 
    colormap jet 
    view(3) 
end