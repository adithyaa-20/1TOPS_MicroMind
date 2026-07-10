class c_1703036_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703036_6;
    c_1703036_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01x1zx001xx00xx00xx11zx00z1zzzx1zxzxzxzxxxxzzxzxzzxzzxzxxxxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
