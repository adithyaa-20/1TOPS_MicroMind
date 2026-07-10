class c_1702724_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702724_6;
    c_1702724_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0100x1001001xz000111x0zxxxz0x1z1xzxzxzzzzzzzxxxxzzxzxzzxxxzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
