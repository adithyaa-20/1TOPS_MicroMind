class c_1701034_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701034_6;
    c_1701034_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x110011zzxxx01xxzz10z1011x110z0zzxxxzzzzxxzxzxxzxzzxzzxzxxzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
