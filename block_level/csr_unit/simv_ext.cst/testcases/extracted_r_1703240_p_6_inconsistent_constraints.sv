class c_1703240_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703240_6;
    c_1703240_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0zzz10zzx10x10x1xz11x0zx1zx001zxzxzxxzzxzzzzzxxxzzzzzxzxxxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
