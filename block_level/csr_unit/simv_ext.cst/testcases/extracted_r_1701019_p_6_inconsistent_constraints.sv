class c_1701019_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701019_6;
    c_1701019_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10z0010001x01xxzx101xzzz011xzxx0zzxxzxxzxzzxzxzzzzxzxxzxxzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
