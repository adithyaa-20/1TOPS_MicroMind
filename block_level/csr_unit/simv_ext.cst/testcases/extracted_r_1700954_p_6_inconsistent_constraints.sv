class c_1700954_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700954_6;
    c_1700954_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xz0zxxx011z01zxzx100x1zx10001zzzzxzxxzxzxxxxzzxxxxzxzzzxxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
