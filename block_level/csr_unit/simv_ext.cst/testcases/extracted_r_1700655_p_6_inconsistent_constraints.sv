class c_1700655_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700655_6;
    c_1700655_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1z111100x1010z0zxxx0zx1111x001xxxzxxzzzxzxxxzzxzxxxxzxzxxxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
