class c_1701926_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701926_6;
    c_1701926_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz0z101x0xxzx0zzx111x1z0x010zx0zzzxzzxxxzxzzzzzxzxxzxzzzzzxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
