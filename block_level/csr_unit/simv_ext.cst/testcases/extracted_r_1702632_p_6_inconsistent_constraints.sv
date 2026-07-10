class c_1702632_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702632_6;
    c_1702632_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1z011xz0x0zz00xx000xx1xz101xxx1zxzzxxxxzxzxzxxzxzxzzzxzzxzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
