class c_1700819_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700819_6;
    c_1700819_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xxzx1x0z011x0xz0x0xx00x111100zzzzxxzxzzxzzxzzzzxxzxxzxzxxxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
