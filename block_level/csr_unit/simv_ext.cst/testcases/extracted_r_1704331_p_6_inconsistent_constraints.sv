class c_1704331_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704331_6;
    c_1704331_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11xzz101zxz0xz00zxz01x110001110xzxzxxxzzxxxxxzxxxxzzzzzzzxzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
