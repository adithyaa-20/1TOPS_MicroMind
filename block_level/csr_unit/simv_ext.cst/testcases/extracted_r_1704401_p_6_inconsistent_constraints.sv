class c_1704401_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704401_6;
    c_1704401_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01xxzzxxx00x1z00000011xxz011z0zxzxxzzxxxxxxxzxxxxzxxxxzxzzxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
