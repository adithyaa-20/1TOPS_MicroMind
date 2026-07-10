class c_1701409_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701409_6;
    c_1701409_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz10xxxzxxx000xz0011xx1xxz0z10x1zzzxxxxzzzzxzzzzxzxxzzzzzzxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
