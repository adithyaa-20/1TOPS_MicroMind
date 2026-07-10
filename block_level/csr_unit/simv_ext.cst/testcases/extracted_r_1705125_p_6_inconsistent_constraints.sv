class c_1705125_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705125_6;
    c_1705125_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zxz101100z000001x101zz11010z11zxzxxzxxzzxxzxxxxzzxzzxzxxxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
