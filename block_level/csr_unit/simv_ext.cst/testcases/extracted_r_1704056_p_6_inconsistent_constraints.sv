class c_1704056_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704056_6;
    c_1704056_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0010zz0z1xxzxzxx10xxx0zx11z11001zzzzzzzxzxzxzxxzxxzxxzxxzzxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
