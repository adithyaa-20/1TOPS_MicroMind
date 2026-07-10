class c_1702513_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702513_6;
    c_1702513_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx1x10zzzzz1z1x11x0z1x0x1x0xx100xxzzzzxzzzxxzxxxzzxxxxxxzxzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
