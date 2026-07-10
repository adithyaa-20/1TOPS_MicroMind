class c_1704717_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704717_6;
    c_1704717_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10xzxz1x0z0z00z11z0011z10z11110xxxxzzxxxzzxzzxzzzzxzxxxzxzxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
