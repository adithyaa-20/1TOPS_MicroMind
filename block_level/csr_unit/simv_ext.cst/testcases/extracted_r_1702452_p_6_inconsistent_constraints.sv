class c_1702452_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702452_6;
    c_1702452_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zzx00xxz0z1xz0z0x0x0xx10zzxzz11xxxzxxzzxzxxxzxxxzzzzzzxzzzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
