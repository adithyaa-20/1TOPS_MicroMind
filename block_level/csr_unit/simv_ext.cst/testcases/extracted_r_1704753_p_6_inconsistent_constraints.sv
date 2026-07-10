class c_1704753_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704753_6;
    c_1704753_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01xxx0011x0xzx1z1xxzx0zz10zzzxx1xzzxxxxzxxxzzzzzxxxxzzzxxzxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
