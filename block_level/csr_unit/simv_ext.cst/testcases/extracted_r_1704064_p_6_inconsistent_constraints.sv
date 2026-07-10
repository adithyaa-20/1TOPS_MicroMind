class c_1704064_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704064_6;
    c_1704064_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0111xx1x0x1z0xxzx1x0x11xxzzx0x0xxxzxxzxxzxzzzzxxxxzxxxzzzxxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
