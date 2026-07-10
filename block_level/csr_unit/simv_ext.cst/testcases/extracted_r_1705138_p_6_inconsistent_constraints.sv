class c_1705138_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705138_6;
    c_1705138_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxz00z0zz101z0x0x11110x00z0xx11xxxzzzxzxxxxzzzzzzxxzzxxzzxzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
