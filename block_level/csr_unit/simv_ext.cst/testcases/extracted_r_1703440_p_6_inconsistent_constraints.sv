class c_1703440_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703440_6;
    c_1703440_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zz0z00x1zxz11zx0z1z1x00z1zz1zz1xxxxxzzxzzxzxzzzxzxxxxxxxxzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
