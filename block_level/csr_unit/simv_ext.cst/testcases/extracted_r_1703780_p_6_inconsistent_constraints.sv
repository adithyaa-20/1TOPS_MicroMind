class c_1703780_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703780_6;
    c_1703780_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxz01xzzz000x0110011x01xxzx0zz00zzxzxxxxxzxxzxxzzxxxzzxzzzzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
