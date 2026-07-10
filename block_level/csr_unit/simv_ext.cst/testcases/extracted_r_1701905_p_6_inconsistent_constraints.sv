class c_1701905_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701905_6;
    c_1701905_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0z1xzxx0xzxx1z110z001z110z11z10xxzxxzxxzzzzzzzxzxzxxzzxzzzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
