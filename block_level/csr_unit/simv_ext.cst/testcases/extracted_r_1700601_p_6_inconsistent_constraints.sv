class c_1700601_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700601_6;
    c_1700601_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0111x1zz0z0x0000z11xx100xxz1x1z0zxzxxxzzxzzzzzzxzxxxxzzxzzxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
