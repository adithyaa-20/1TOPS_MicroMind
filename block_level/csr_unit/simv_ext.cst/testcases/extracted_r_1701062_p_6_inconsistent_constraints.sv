class c_1701062_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701062_6;
    c_1701062_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz000z11z110x1x0z000x1xz11zxz010xzxzzzzxzzzzxxxxzzxzxzzxxxzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
