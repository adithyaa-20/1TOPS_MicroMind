class c_1702131_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702131_6;
    c_1702131_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z1z111101x0z1x00z11x1x0z11x0xzzzzxxxzxxxzzzzxxxzzzxzxxxxxzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
