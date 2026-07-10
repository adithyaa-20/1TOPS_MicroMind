class c_1704747_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704747_6;
    c_1704747_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1xxxzxzxzxzzx1xx010z0zxzzzx010xzzxzzzzxxxzxzzzxxxzxxxxzzzxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
