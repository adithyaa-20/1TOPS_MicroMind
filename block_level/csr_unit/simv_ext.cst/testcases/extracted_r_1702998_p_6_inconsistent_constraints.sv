class c_1702998_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702998_6;
    c_1702998_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11z1zxz0xz1x1x00z00011z011x1z0xxxzzzzxzxxzxxzzzxzxzzxzxxxzxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
