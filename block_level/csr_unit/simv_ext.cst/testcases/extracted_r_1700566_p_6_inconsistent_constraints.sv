class c_1700566_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700566_6;
    c_1700566_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00011x1x0011110z01111z0z0x0z1z0zxzxxzzzzzxxxxzxzxxzzxxxxzxxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
