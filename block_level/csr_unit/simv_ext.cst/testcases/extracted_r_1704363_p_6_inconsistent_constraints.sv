class c_1704363_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704363_6;
    c_1704363_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxxz1xzz1zzzx0zxzzz001xxzxx10zz0zxzzzxxxxzzxxxzxxzxxxzzxxzxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
