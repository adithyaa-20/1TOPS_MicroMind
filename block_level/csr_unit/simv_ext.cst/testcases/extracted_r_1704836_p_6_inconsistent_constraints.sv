class c_1704836_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704836_6;
    c_1704836_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01zxx001zz0110xz00z111z0x111x0xzxxxzzxxxzzxzzzxxzxxxzxxzzxxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
