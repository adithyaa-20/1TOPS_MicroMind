class c_325_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_325_5;
    c_325_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz1101x1001z1z0z1zz101z1x0110xzxzzxzxzxxxxzxzzzzxzzzzzzzxzxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
