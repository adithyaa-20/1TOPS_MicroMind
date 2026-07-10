class c_1701706_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701706_6;
    c_1701706_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x0010xz001zz1z01xxz0z1z0xzz0xzzxzxzxxxxzxxxzzxzxxzxzxzzxzzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
