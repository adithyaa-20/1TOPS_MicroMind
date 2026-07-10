class c_1703454_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703454_6;
    c_1703454_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx10x0xzz0zx0zx0xzxzxx1xxzzzx111zzzxzzxzzxxzxxzzxzzxzxxxzzzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
