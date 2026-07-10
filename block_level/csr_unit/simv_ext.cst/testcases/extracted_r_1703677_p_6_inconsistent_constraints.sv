class c_1703677_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703677_6;
    c_1703677_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zxzzx0z1xxzxxx0xxzz100z01xxzx00zxzxzxxzxxxzzzzxzxzzzzzxzzxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
