class c_1704731_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704731_6;
    c_1704731_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "000zz1101z1xxzxx001x0010z0zz0z0zzzxxxxxzxxxxzzxzxxzxxzxxxzxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
