class c_1702014_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702014_6;
    c_1702014_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00zxx1z11z11z0zxz1zxx0xxz11x1x10xxxzzzzxxzxzxzzxxzxzzxxxzxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
