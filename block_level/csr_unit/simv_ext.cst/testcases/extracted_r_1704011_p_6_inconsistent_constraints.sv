class c_1704011_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704011_6;
    c_1704011_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzz00xx00z1zz00zxzxxxzz01111zx10xzxzzzxxzzxzzxzxzxzxzzxxxxxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
