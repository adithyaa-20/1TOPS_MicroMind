class c_1704825_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704825_6;
    c_1704825_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zxzzz11xz0z1x1x00x10z011x1zzx10xzzzxzzxzzzxzzxzxxzzzzzxzxxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
