class c_1704850_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704850_6;
    c_1704850_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01xzz10x1xz1x10xxxzz0xzx0001z1zzxxzzxzzzzxxxzzzzzxzzxzxxxxzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
