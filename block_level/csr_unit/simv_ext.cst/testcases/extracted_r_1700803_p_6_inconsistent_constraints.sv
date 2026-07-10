class c_1700803_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700803_6;
    c_1700803_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0x1x0z0z1xxx1011x1011zz000z001xxzzxzzzzzxzxxxzxzxxzxzxxxxzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
