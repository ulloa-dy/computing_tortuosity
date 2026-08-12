function [h,k,a,b,phi] = ellipse_dims(inDir)   
    images = dir(fullfile(inDir,'*.png')); % only change '*.png' to correct image type
    
    width_lb = inf; 
    width_ub = 0; 

    height_lb = inf; 
    height_ub = 0; 
    h = 0; 
    k = 0; 
    phi = 0; 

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

        bw = bwareafilt(bw, 1);
        s = regionprops(bw, 'Centroid', 'Orientation');
        % imshow(bw)
        [y,x] = find(bw);

        y = y-s.Centroid(2);
        x = x -s.Centroid(1);

        angle = deg2rad(s.Orientation);
        
        rot_mat = [cos(-angle), -sin(-angle);
            sin(-angle), cos(-angle)];

        rot_coords = rot_mat*[x';y'];

        x = rot_coords(1,:);
        y = rot_coords(2,:);



        if min(y) < height_lb
            height_lb = min(y);
        end
        if max(y) > height_ub
            height_ub = max(y);
        end
        if min(x) < width_lb
            width_lb = min(x);
        end
        if max(x) > width_ub
            width_ub = max(x);
        end

        h = h + s.Centroid(1);
        k = k + s.Centroid(2);
        phi = phi+angle;
    end

    width = width_ub - width_lb;
    height = height_ub - height_lb;
    
    h = h/length(images); 
    k = k/length(images);
    phi = phi/length(images);

    a = width/sqrt(2);
    b = height/sqrt(2);
    
    % theta = linspace(0, 2*pi, 100);
    % ellipse_x = center(1) + a * cos(theta) * cos(phi) - b * sin(theta) * sin(phi);
    % ellipse_y = center(2) + a * cos(theta) * sin(phi) + b * sin(theta) * cos(phi);
    % s
end