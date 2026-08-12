function [bw] = blur(bw)
    windowSize=3;  % Decide as per your requirements
    kernel=ones(windowSize)/windowSize^2;
    result=conv2(single(bw),kernel,'same');
    result=result>0.5;
    bw(~result)=0; 
end