class c_1702320_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702320_6;
    c_1702320_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzzz0x0z0zz0zz0x000z01xxzzz1zz10xxzzxzxzxxxxxzzxzxxzxxxxzxxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
