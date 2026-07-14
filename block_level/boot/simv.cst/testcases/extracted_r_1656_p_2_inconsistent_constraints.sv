class c_1656_2;
    rand bit[31:0] araddr; // rand_mode = ON 

    constraint in_range_c_this    // (constraint_mode = ON) (boot_sequenceitem.sv:33)
    {
       ((araddr[31:12]) == 20'h0);
    }
    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (boot_seq.sv:386)
    {
       ((araddr[31:12]) != 20'h0);
    }
endclass

program p_1656_2;
    c_1656_2 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xz1zzzz1x1zz011zx0x11x1z000z10xxzxxzxxzzxxzxxxxxzxzzxxzxxxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
