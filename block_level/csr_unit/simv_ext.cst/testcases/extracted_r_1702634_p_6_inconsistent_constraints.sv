class c_1702634_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702634_6;
    c_1702634_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00z1xzx00xx1zz0101100x1x1110x1zzzzxzxxxzzxzxxxzzzzxzxzxzzxzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
