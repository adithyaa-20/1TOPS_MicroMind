class c_82_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_82_6;
    c_82_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zxz111100101z0zx00x0zxz1z1x0xz0zxxzxzzzzzzzxzxxxzxzzxxzxxzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
