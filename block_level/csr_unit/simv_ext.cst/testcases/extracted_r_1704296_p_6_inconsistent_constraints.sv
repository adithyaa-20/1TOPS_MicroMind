class c_1704296_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704296_6;
    c_1704296_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x1z1zxx0x0z11x10z0z001x11xz0zxzzxxzxzzzzzxzxzzxzzxxzzzxxzzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
