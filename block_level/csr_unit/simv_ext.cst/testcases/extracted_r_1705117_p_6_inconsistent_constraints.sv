class c_1705117_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705117_6;
    c_1705117_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x00x0zx100x1xz101zxx1xx10zxxx1xzxzzzxzzxzxzxzzxzzzzxxzxxxzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
