class c_1704466_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704466_6;
    c_1704466_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x000zz010z0xxxxz010x111zx1zz0000xzxxzxzxxzzxzzzxxzxxxzzxxxxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
