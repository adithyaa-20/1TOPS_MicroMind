class c_1703636_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703636_6;
    c_1703636_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xxx1xz1x10xx011zx110xx0z1x0z01xxzxzzzzxxzxzzzzzxzzzzzxxxxxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
